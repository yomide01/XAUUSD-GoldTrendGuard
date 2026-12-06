//+------------------------------------------------------------------+
//|                                              GoldTrendGuard.mq5  |
//|  XAUUSD trend-following Expert Advisor for MetaTrader 5           |
//|                                                                  |
//|  Strategy (evidence-based core, see reports/ in project folder):  |
//|   - Daily bias: close vs SMA(200) + 50-day momentum, and daily    |
//|     ADX(14) >= Min Daily ADX (trend strong enough to trade)       |
//|   - Entry: fresh H1 Donchian(20) breakout in the bias direction,  |
//|     judged on CLOSED bars; retried within the bar if spread or    |
//|     news blocked the first attempt                                |
//|   - Stop: 2.5 x ATR(14). Breakeven at +0.75R and a profit lock    |
//|     1.5R behind the best price, both checked every tick; 4 x ATR  |
//|     chandelier trail on bar close; exit on daily bias flip        |
//|   - Risk: fixed % of equity per trade, one position at a time     |
//|   - Circuit breakers: daily loss limit (today's losses only),     |
//|     max drawdown from peak (retries closing until flat),          |
//|     spread / hours / Friday filters, high-impact news filter      |
//|   - NO grid, NO martingale, NO averaging down. Every trade has SL |
//+------------------------------------------------------------------+
#property copyright   "GoldTrendGuard"
#property version     "1.26"
#property description "XAUUSD trend follower: daily bias + ADX filter, H1 Donchian breakout, ATR stop, breakeven + profit lock, hard risk limits. No grid/martingale."

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Canvas\Canvas.mqh>

enum ENUM_DIR_MODE
  {
   DIR_BOTH       = 0, // Both
   DIR_LONG_ONLY  = 1, // Long Only
   DIR_SHORT_ONLY = 2  // Short Only
  };

#define SIGNAL_TF      PERIOD_H1   // tested and validated on H1 only
#define ORDER_COMMENT  "GTG"
#define GTG_VERSION    "1.26"

//--- inputs (variable names unchanged so existing .set files keep working)
input group "General"
input ulong            InpMagic           = 20261127;   // Magic Number
input ENUM_DIR_MODE    InpDirection       = DIR_BOTH;   // Trade Direction

input group "Risk Management"
input double           InpRiskPct         = 1.0;        // Risk Per Trade (%)
input double           InpMaxLot          = 5.0;        // Max Lot Size
input double           InpMaxMarginUse    = 30.0;       // Max Margin Use (%)
input double           InpDailyLossPct    = 2.0;        // Daily Loss Limit (%)
input double           InpMaxDDPct        = 25.0;       // Max Drawdown (%)
input int              InpMaxTradesPerDay = 2;          // Max Trades Per Day

input group "Trend Filter"
input int              InpRegimeMA        = 200;        // SMA Period
input int              InpMomentumDays    = 50;         // Momentum Period
input double           InpMinDailyADX     = 23;         // Min Daily ADX

input group "Entry"
input int              InpDonchian        = 20;         // Breakout Period
input int              InpATRPeriod       = 14;         // ATR Period

input group "Exit"
input double           InpSLATR           = 2.5;        // Stop Loss (ATR)
input double           InpTrailATR        = 4.0;        // Trailing Stop (ATR)
input double           InpBreakevenR      = 0.75;       // Breakeven (R)
input double           InpLockGapR        = 1.5;        // Profit Lock Gap (R)
input bool             InpExitOnRegimeFlip= true;       // Exit On Trend Reversal
input int              InpMaxHoldBars     = 600;        // Max Hold (Bars)

input group "Filters"
input int              InpMaxSpreadPts    = 60;         // Max Spread (cents)
input int              InpStartHour       = 1;          // Start Hour
input int              InpEndHour         = 22;         // End Hour
input bool             InpFridayFilter    = true;       // Friday Filter
input int              InpFridayCutHour   = 19;         // Friday Entry Cutoff Hour
input int              InpSlippagePts     = 30;         // Max Slippage (cents)
input bool             InpResetHalt       = false;      // Reset Drawdown Halt On Start

input group "News Filter"
input bool             InpNewsFilter      = true;       // News Filter
input int              InpNewsBefore      = 30;         // Minutes Before
input int              InpNewsAfter       = 30;         // Minutes After
input string           InpNewsCurrency    = "USD";      // News Currency

input group "Dashboard"
input bool             InpShowPanel       = true;       // Show Dashboard
input int              InpPanelX          = 12;         // Position X
input int              InpPanelY          = 28;         // Position Y
input bool             InpChartColors     = true;       // Green/Red Candles
input bool             InpWatermark       = true;       // Show Watermark

//--- globals
CTrade         g_trade;
CPositionInfo  g_pos;
int            g_hATR      = INVALID_HANDLE;
int            g_hMA       = INVALID_HANDLE;
int            g_hADXD1    = INVALID_HANDLE;
datetime       g_lastBar   = 0;
int            g_dayKey    = -1;
double         g_dayStartEq= 0.0;
int            g_tradesToday = 0;
bool           g_dayBlocked  = false;
double         g_closedToday = 0.0;      // realised P/L of this EA today (kept up to date by OnTradeTransaction)
string         g_gvDayBlk, g_gvBalChk;
bool           g_chartOn       = false;   // a visible chart exists (live or visual test)
double         g_openLossStart = 0.0;     // open loss already carried at the start of the day
bool           g_entryRetry    = false;   // entry blocked by a temporary condition: retry within the bar
datetime       g_lastRetry     = 0;
datetime       g_lastFlatTry   = 0;
string         g_gvPeak, g_gvHalt;
string         g_gvOls, g_gvOlsK;         // today's carried-in open loss and its day key (survive restarts)
datetime       g_dayStart      = 0;       // 00:00 server time of the current day
bool           g_startupDone   = false;   // start-up housekeeping done on the first connected tick
bool           g_newsLogged    = false;   // "signal waiting: news" printed once per bar
datetime       g_modFailAt     = 0;       // last failed stop modification (throttles retries)

//--- dashboard state
const string   DP = "GTG_D_";
bool           g_dashOn        = false;
bool           g_dashCollapsed = false;
uint           g_dashLastMs    = 0;
uint           g_dashToggleMs  = 0;
double         g_dashAtr       = 0.0;
int            g_dashRegime    = 0;
double         g_dashAdx       = 0.0;

long           g_chartFg       = 0;

//--- news filter state (high-impact events from the MT5 economic calendar)
datetime       g_newsTimes[];
string         g_newsNames[];
datetime       g_newsLoaded    = 0;
datetime       g_newsGoodAt    = 0;       // last successful calendar load
bool           g_newsOk        = false;
bool           g_newsWarned    = false;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRiskPct <= 0.0 || InpRiskPct > 5.0)
     { Print("RiskPct must be in (0,5]"); return INIT_PARAMETERS_INCORRECT; }
   if(InpDonchian < 2 || InpATRPeriod < 2 || InpSLATR <= 0.0)
     { Print("Invalid entry/exit parameters"); return INIT_PARAMETERS_INCORRECT; }
   if(InpStartHour < 0 || InpStartHour > 23 || InpEndHour < 0 || InpEndHour > 24 || InpStartHour == InpEndHour)
     { Print("Invalid hour parameters (Start 0-23, End 0-24, Start must differ from End; 0/24 = all day)"); return INIT_PARAMETERS_INCORRECT; }
   if(InpFridayCutHour < 0 || InpFridayCutHour > 24)
     { Print("Friday Entry Cutoff Hour must be 0-24"); return INIT_PARAMETERS_INCORRECT; }
   if(InpMaxLot <= 0.0 || InpMaxMarginUse <= 0.0 || InpMaxMarginUse > 100.0)
     { Print("Max Lot must be > 0 and Max Margin Use in (0,100]"); return INIT_PARAMETERS_INCORRECT; }
   if(InpDailyLossPct < 0.0 || InpMaxDDPct < 0.0 || InpMaxDDPct >= 100.0 || InpMaxTradesPerDay < 1)
     { Print("Daily Loss >= 0, Max Drawdown in [0,100), Max Trades Per Day >= 1"); return INIT_PARAMETERS_INCORRECT; }
   if(InpRegimeMA < 0 || InpMomentumDays < 0 || InpMinDailyADX < 0.0 || InpMaxHoldBars < 0)
     { Print("Trend filter / hold inputs must not be negative (0 = off)"); return INIT_PARAMETERS_INCORRECT; }
   if(InpTrailATR < 0.0 || InpBreakevenR < 0.0 || InpLockGapR < 0.0)
     { Print("Trail / breakeven / lock inputs must not be negative (0 = off)"); return INIT_PARAMETERS_INCORRECT; }
   if(InpMaxSpreadPts < 0 || InpSlippagePts < 0 || InpNewsBefore < 0 || InpNewsAfter < 0)
     { Print("Spread / slippage / news minutes must not be negative"); return INIT_PARAMETERS_INCORRECT; }

   //--- an input change re-runs OnInit WITHOUT resetting globals: start from a clean state
   g_lastBar = 0; g_entryRetry = false; g_lastRetry = 0; g_lastFlatTry = 0; g_dayBlocked = false;
   g_newsLoaded = 0; g_newsGoodAt = 0; g_newsOk = false; g_newsWarned = false; g_newsLogged = false;
   ArrayResize(g_newsTimes, 0); ArrayResize(g_newsNames, 0);
   g_startupDone = false; g_modFailAt = 0;
   g_dashAtr = 0.0; g_dashRegime = 0; g_dashAdx = 0.0;

   string s = _Symbol; StringToUpper(s);
   if(StringFind(s, "XAU") < 0 && StringFind(s, "GOLD") < 0)
      Print("WARNING: GoldTrendGuard is designed for XAUUSD/GOLD, attached to ", _Symbol);

   TesterHideIndicators(true);   // keep the visual tester chart clean for the dashboard
   g_hATR = iATR(_Symbol, SIGNAL_TF, InpATRPeriod);
   if(g_hATR == INVALID_HANDLE) { Print("iATR failed: ", GetLastError()); return INIT_FAILED; }
   if(InpRegimeMA > 0)
     {
      g_hMA = iMA(_Symbol, PERIOD_D1, InpRegimeMA, 0, MODE_SMA, PRICE_CLOSE);
      if(g_hMA == INVALID_HANDLE) { Print("iMA failed: ", GetLastError()); return INIT_FAILED; }
     }
   g_hADXD1 = iADX(_Symbol, PERIOD_D1, 14);
   if(g_hADXD1 == INVALID_HANDLE) { Print("iADX failed: ", GetLastError()); return INIT_FAILED; }

   g_trade.SetExpertMagicNumber(InpMagic);
   g_trade.SetDeviationInPoints((ulong)MathMax(1, MathRound(InpSlippagePts * 0.01 / _Point)));   // cents -> broker points
   g_trade.SetTypeFillingBySymbol(_Symbol);
   g_trade.SetMarginMode();
   g_trade.LogLevel(LOG_LEVEL_ERRORS);

   // keyed by ACCOUNT too: terminal global variables are shared by every account used in this terminal
   long login = AccountInfoInteger(ACCOUNT_LOGIN);
   g_gvPeak = StringFormat("GTG_%I64d_%s_%I64u_peak", login, _Symbol, InpMagic);
   g_gvHalt = StringFormat("GTG_%I64d_%s_%I64u_halt", login, _Symbol, InpMagic);
   g_gvDayBlk = StringFormat("GTG_%I64d_%s_%I64u_dayblk", login, _Symbol, InpMagic);
   g_gvBalChk = StringFormat("GTG_%I64d_%s_%I64u_balchk", login, _Symbol, InpMagic);
   g_gvOls    = StringFormat("GTG_%I64d_%s_%I64u_ols", login, _Symbol, InpMagic);
   g_gvOlsK   = StringFormat("GTG_%I64d_%s_%I64u_olsk", login, _Symbol, InpMagic);
   if(MQLInfoInteger(MQL_TESTER))
     {
      GlobalVariableDel(g_gvPeak); GlobalVariableDel(g_gvHalt); GlobalVariableDel(g_gvDayBlk);
      GlobalVariableDel(g_gvBalChk); GlobalVariableDel(g_gvOls); GlobalVariableDel(g_gvOlsK);
     }
   g_dayKey = -1;                    // force today's numbers to be rebuilt from history
   // peak / halt reset / offline balance operations / stale keys are handled in Startup() on the first
   // connected tick: at terminal start-up the account, positions and history are not synced yet

   //--- log symbol economics so tick-value anomalies are visible
   double p1 = 0.0, ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(ask > 0 && OrderCalcProfit(ORDER_TYPE_BUY, _Symbol, 1.0, ask, ask + 1.0, p1))
      PrintFormat("%s: digits=%d point=%g contract=%g tickValue=%g tickSize=%g  P/L of 1 lot per $1 move=%.2f %s",
                  _Symbol, _Digits, _Point, SymbolInfoDouble(_Symbol, SYMBOL_TRADE_CONTRACT_SIZE),
                  SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE), SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE),
                  p1, AccountInfoString(ACCOUNT_CURRENCY));

   // a visible chart exists (live, or a visual test): style it independently of the dashboard switch
   g_chartOn = !MQLInfoInteger(MQL_OPTIMIZATION) && !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));
   g_dashOn  = InpShowPanel && g_chartOn;
   if(g_chartOn)
     {
      g_chartFg = ChartGetInteger(0, CHART_FOREGROUND);
      ChartSetInteger(0, CHART_FOREGROUND, false);   // keep candles in front of the watermark / behind the panel
      ChartStyleApply();
      WmDraw(true);
      EventSetTimer(1);
      if(g_dashOn) DashUpdate(true);
     }
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_hATR != INVALID_HANDLE)   { IndicatorRelease(g_hATR);   g_hATR   = INVALID_HANDLE; }
   if(g_hMA  != INVALID_HANDLE)   { IndicatorRelease(g_hMA);    g_hMA    = INVALID_HANDLE; }
   if(g_hADXD1 != INVALID_HANDLE) { IndicatorRelease(g_hADXD1); g_hADXD1 = INVALID_HANDLE; }
   EventKillTimer();
   if(g_chartOn) { DashDestroy(); WmDestroy(); ChartStyleRestore(); ChartSetInteger(0, CHART_FOREGROUND, g_chartFg); }
   // balance ops after this are caught next start (only once start-up ran: otherwise offline ops would be skipped)
   if(!MQLInfoInteger(MQL_TESTER) && g_startupDone) GlobalVariableSet(g_gvBalChk, (double)TimeTradeServer());
   if(!MQLInfoInteger(MQL_TESTER)) GlobalVariablesFlush();
   Comment("");
  }

//+------------------------------------------------------------------+
//| One-time housekeeping on the first tick with a live connection    |
//+------------------------------------------------------------------+
void Startup()
  {
   g_startupDone = true;
   bool tester = (bool)MQLInfoInteger(MQL_TESTER);
   if(!GlobalVariableCheck(g_gvPeak)) GlobalVariableSet(g_gvPeak, AccountInfoDouble(ACCOUNT_EQUITY));
   CatchUpBalanceOps();              // deposits / withdrawals made while the EA was not running (BEFORE a reset)
   if(InpResetHalt && !tester)
     {
      GlobalVariableDel(g_gvHalt); GlobalVariableDel(g_gvDayBlk);
      GlobalVariableSet(g_gvPeak, AccountInfoDouble(ACCOUNT_EQUITY));
      g_dayBlocked = false;
      Print("Drawdown halt reset by input: peak set to current equity. Set 'Reset Drawdown Halt On Start' back to false.");
     }
   if(!tester)
     {
      CleanStaleKeys();
      if(!GlobalVariableCheck(g_gvBalChk))
         GlobalVariableSet(g_gvBalChk, (double)TimeTradeServer());   // first run: start the record now, not at shutdown
      GlobalVariablesFlush();
     }
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   if(!g_startupDone)
     {
      if(!MQLInfoInteger(MQL_TESTER) && !TerminalInfoInteger(TERMINAL_CONNECTED)) return;
      Startup();
     }
   UpdateDay();
   bool guardsOk = RiskGuards();
   DashUpdate(false);
   if(!guardsOk) return;
   BreakevenTick();

   datetime bar = iTime(_Symbol, SIGNAL_TF, 0);
   if(bar == 0) return;
   if(bar == g_lastBar)
     {
      // a signal blocked by spread / news / data earlier in this bar is retried every 5 seconds
      if(g_entryRetry && CountPositions() == 0 && TimeCurrent() - g_lastRetry >= 5)
        { g_lastRetry = TimeCurrent(); CheckEntry(g_dashAtr, g_dashRegime); }
      return;
     }

   if(Bars(_Symbol, SIGNAL_TF) < InpDonchian + InpATRPeriod + 5) return;

   // indicator / daily data not ready on the first tick of a bar (common right after a start or a
   // data gap): keep trying for up to 60 s instead of silently losing the whole hour
   bool   late   = (TimeCurrent() - bar >= 60);
   double atr    = Atr(1);
   bool   ready  = false;
   int    regime = Regime(ready);    // +1 bull, -1 bear, 0 neutral/unknown, 2 both allowed
   if((atr <= 0.0 || !ready) && !late) return;
   g_lastBar    = bar;
   g_entryRetry = false;
   g_newsLogged = false;
   if(atr <= 0.0) { PrintFormat("ATR not available for bar %s - bar skipped", TimeToString(bar)); return; }
   if(!ready) regime = 0;
   g_dashAtr = atr; g_dashRegime = regime; g_dashAdx = DailyADX();

   ManagePositions(atr, regime);

   if(CountPositions() == 0)
      CheckEntry(atr, regime);

   DashUpdate(true);
  }

//+------------------------------------------------------------------+
void OnTimer() { DashUpdate(true); }

//+------------------------------------------------------------------+
//| Trade events: keep today's realised P/L current, tidy per-trade   |
//| global variables, and adjust the drawdown baseline for deposits   |
//| and withdrawals so cash movements never trigger the halt.         |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
  {
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD || !HistoryDealSelect(trans.deal)) return;
   long     dtype = HistoryDealGetInteger(trans.deal, DEAL_TYPE);
   datetime dtime = (datetime)HistoryDealGetInteger(trans.deal, DEAL_TIME);
   if(IsCashOp(dtype))
     {
      if(!g_startupDone) return;      // Startup() -> CatchUpBalanceOps() counts it from the history instead
      double amt = HistoryDealGetDouble(trans.deal, DEAL_PROFIT);   // + deposit/credit, - withdrawal/credit removal
      if(GlobalVariableCheck(g_gvPeak)) GlobalVariableSet(g_gvPeak, MathMax(0.0, GlobalVariableGet(g_gvPeak) + amt));
      if(dtype == DEAL_TYPE_BALANCE) g_dayStartEq += amt;            // credit is not part of the balance
      if(!MQLInfoInteger(MQL_TESTER))
        {
         datetime now = TimeTradeServer();
         GlobalVariableSet(g_gvBalChk, (double)(dtime > now ? dtime : now));   // never counted twice
         GlobalVariablesFlush();
        }
      PrintFormat("Balance/credit operation %.2f: drawdown and daily baselines adjusted", amt);
      return;
     }
   if(HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol || (ulong)HistoryDealGetInteger(trans.deal, DEAL_MAGIC) != InpMagic) return;
   long e = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
   // a deal stamped before today's 00:00 that arrives after the day rollover belongs to yesterday;
   // one that arrives before UpdateDay() ran is discarded with the rebuild from history
   if(g_dayKey >= 0 && dtime >= g_dayStart)
     {
      if(e == DEAL_ENTRY_IN) g_closedToday += DealCosts(trans.deal);   // entry commission / fee
      else if(e == DEAL_ENTRY_OUT || e == DEAL_ENTRY_OUT_BY)
         g_closedToday += HistoryDealGetDouble(trans.deal, DEAL_PROFIT) + HistoryDealGetDouble(trans.deal, DEAL_SWAP) + DealCosts(trans.deal);
     }
   if(e != DEAL_ENTRY_OUT && e != DEAL_ENTRY_OUT_BY) return;
   ulong pid = (ulong)HistoryDealGetInteger(trans.deal, DEAL_POSITION_ID);
   if(!PositionSelectByTicket(pid)) { GlobalVariableDel(RiskKey(pid)); GlobalVariableDel(RiskKey(pid) + "M"); }
  }

// deposits, withdrawals and broker credit/bonus change equity without any trading
bool IsCashOp(long dtype) { return dtype == DEAL_TYPE_BALANCE || dtype == DEAL_TYPE_CREDIT || dtype == DEAL_TYPE_BONUS; }

// commission + fee of a deal (both are negative when charged)
double DealCosts(ulong deal) { return HistoryDealGetDouble(deal, DEAL_COMMISSION) + HistoryDealGetDouble(deal, DEAL_FEE); }

// the collapse button is read by polling its pressed state inside DashUpdate, because the
// Strategy Tester does not deliver chart events to an EA - this handler only speeds it up live
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_CLICK && sparam == DP + "btn") DashUpdate(true);
   if(id == CHARTEVENT_CHART_CHANGE) { WmDraw(false); DashUpdate(false); }   // throttled: scrolling/zooming fires this a lot
  }

//+------------------------------------------------------------------+
//| Day rollover & daily loss bookkeeping                             |
//+------------------------------------------------------------------+
// New server day, or first tick after a (re)start: rebuild today's numbers from the trade
// history so a terminal restart or input change cannot reset the daily limits.
void UpdateDay()
  {
   datetime now = TimeCurrent();
   MqlDateTime t; TimeToStruct(now, t);
   int key = t.year * 1000 + t.day_of_year;
   if(key != g_dayKey)
     {
      g_dayKey      = key;
      g_dayStart    = now - (now % 86400);      // computed, not iTime(D1): works even before D1 history is loaded
      g_closedToday = 0.0;
      g_tradesToday = 0;
      ulong ids[]; int nIds = 0;
      if(HistorySelect(g_dayStart, now + 60))
         for(int i = 0; i < HistoryDealsTotal(); i++)
           {
            ulong d = HistoryDealGetTicket(i);
            if(d == 0 || HistoryDealGetString(d, DEAL_SYMBOL) != _Symbol || (ulong)HistoryDealGetInteger(d, DEAL_MAGIC) != InpMagic) continue;
            if((datetime)HistoryDealGetInteger(d, DEAL_TIME) < g_dayStart) continue;
            long e = HistoryDealGetInteger(d, DEAL_ENTRY);
            if(e == DEAL_ENTRY_IN)
              {
               g_closedToday += DealCosts(d);
               // count positions, not deals: a partially filled entry produces several IN deals
               ulong pid = (ulong)HistoryDealGetInteger(d, DEAL_POSITION_ID);
               bool seen = false;
               for(int k = 0; k < nIds && !seen; k++) seen = (ids[k] == pid);
               if(!seen) { ArrayResize(ids, nIds + 1); ids[nIds++] = pid; g_tradesToday++; }
              }
            else if(e == DEAL_ENTRY_OUT || e == DEAL_ENTRY_OUT_BY)
               g_closedToday += HistoryDealGetDouble(d, DEAL_PROFIT) + HistoryDealGetDouble(d, DEAL_SWAP) + DealCosts(d);
           }
      g_dayStartEq = AccountInfoDouble(ACCOUNT_BALANCE) - g_closedToday;   // balance at the start of the day

      // open loss carried in from yesterday. Saved per day: after a restart the CURRENT open loss
      // would otherwise be taken as "carried in" and today's earlier loss would be forgotten
      if(GlobalVariableCheck(g_gvOlsK) && GlobalVariableCheck(g_gvOls) && (int)GlobalVariableGet(g_gvOlsK) == key)
         g_openLossStart = GlobalVariableGet(g_gvOls);
      else
        {
         g_openLossStart = MathMin(0.0, OpenPL(g_dayStart));   // only positions opened before today
         GlobalVariableSet(g_gvOls, g_openLossStart);
         GlobalVariableSet(g_gvOlsK, key);
        }
      g_dayBlocked = GlobalVariableCheck(g_gvDayBlk) && (int)GlobalVariableGet(g_gvDayBlk) == key;
     }
  }

// open profit/loss of this EA's positions (incl. swap); openedBefore > 0 limits it to older positions
double OpenPL(datetime openedBefore = 0)
  {
   double s = 0.0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
      if(g_pos.SelectByIndex(i) && g_pos.Symbol() == _Symbol && g_pos.Magic() == InpMagic)
         if(openedBefore == 0 || g_pos.Time() < openedBefore)
            s += g_pos.Profit() + g_pos.Swap();
   return s;
  }

bool TradeAllowed()
  {
   if(MQLInfoInteger(MQL_TESTER)) return true;
   return TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && MQLInfoInteger(MQL_TRADE_ALLOWED);
  }

//+------------------------------------------------------------------+
//| Returns false when trading must stop (positions are flattened)    |
//+------------------------------------------------------------------+
// while halted or paused, keep trying (every 10 s) to close anything still open,
// e.g. when the first attempt hit a closed market or a rejected request
void RetryFlatten(string why)
  {
   if(CountPositions() == 0 || TimeCurrent() - g_lastFlatTry < 10) return;
   g_lastFlatTry = TimeCurrent();
   CloseAll(why);
  }

bool RiskGuards()
  {
   if(GlobalVariableCheck(g_gvHalt) && GlobalVariableGet(g_gvHalt) > 0.5) { RetryFlatten("maxDD retry"); return false; }

   double eq   = AccountInfoDouble(ACCOUNT_EQUITY);
   if(eq <= 0.0) return false;                     // empty account: nothing to trade, never a drawdown halt
   double peak = GlobalVariableGet(g_gvPeak);
   if(eq > peak) { peak = eq; GlobalVariableSet(g_gvPeak, peak); }

   if(InpMaxDDPct > 0.0 && peak > 0.0 && eq <= peak * (1.0 - InpMaxDDPct / 100.0))
     {
      PrintFormat("MAX DRAWDOWN breached: equity %.2f peak %.2f -> closing all & halting", eq, peak);
      GlobalVariableSet(g_gvHalt, 1.0);
      if(!MQLInfoInteger(MQL_TESTER)) GlobalVariablesFlush();   // survive a terminal crash
      CloseAll("maxDD");
      g_lastFlatTry = TimeCurrent();
      return false;
     }
   if(g_dayBlocked) { RetryFlatten("dailyDD retry"); return false; }
   // daily loss counts only what was lost TODAY:
   //  - trades closed today, minus the open loss they already carried at the start of the day
   //  - plus any NEW open loss (open profit given back while still in profit is not a loss)
   double dayLoss = g_closedToday + MathMin(0.0, OpenPL()) - g_openLossStart;
   if(InpDailyLossPct > 0.0 && g_dayStartEq > 0.0 && dayLoss <= -g_dayStartEq * InpDailyLossPct / 100.0)
     {
      PrintFormat("DAILY LOSS limit hit: %.2f today on a day-start balance of %.2f -> closing all, paused until next day", dayLoss, g_dayStartEq);
      g_dayBlocked = true;
      GlobalVariableSet(g_gvDayBlk, g_dayKey);
      if(!MQLInfoInteger(MQL_TESTER)) GlobalVariablesFlush();
      CloseAll("dailyDD");
      g_lastFlatTry = TimeCurrent();
      return false;
     }
   return true;
  }

//+------------------------------------------------------------------+
double Atr(int shift)
  {
   if(BarsCalculated(g_hATR) <= shift) return 0.0;
   double b[];
   if(CopyBuffer(g_hATR, 0, shift, 1, b) != 1) return 0.0;
   return b[0];
  }

//+------------------------------------------------------------------+
//| D1 regime from the last CLOSED daily bar                          |
//+------------------------------------------------------------------+
// ready = false when the daily data or SMA is not available yet (as opposed to a genuinely neutral bias)
int Regime(bool &ready)
  {
   ready = false;
   int bull = 0, bear = 0, used = 0;
   double c1 = 0.0;
   if(InpRegimeMA > 0 || InpMomentumDays > 0)
     {
      c1 = iClose(_Symbol, PERIOD_D1, 1);
      if(c1 <= 0.0) return 0;
     }

   if(InpRegimeMA > 0)
     {
      if(BarsCalculated(g_hMA) < InpRegimeMA + 2) return 0;
      double ma[];
      if(CopyBuffer(g_hMA, 0, 1, 1, ma) != 1 || ma[0] <= 0.0) return 0;
      used++;
      if(c1 > ma[0]) bull++; else if(c1 < ma[0]) bear++;
     }
   if(InpMomentumDays > 0)
     {
      double cN = iClose(_Symbol, PERIOD_D1, 1 + InpMomentumDays);
      if(cN <= 0.0) return 0;
      used++;
      if(c1 > cN) bull++; else if(c1 < cN) bear++;
     }
   ready = true;
   if(used == 0) return 2;          // both filters switched off: longs and shorts allowed
   if(bull == used) return 1;
   if(bear == used) return -1;
   return 0;
  }

//+------------------------------------------------------------------+
int CountPositions()
  {
   int n = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
      if(g_pos.SelectByIndex(i) && g_pos.Symbol() == _Symbol && g_pos.Magic() == InpMagic) n++;
   return n;
  }

//+------------------------------------------------------------------+
bool EntryWindowOpen()
  {
   MqlDateTime t; TimeToStruct(TimeCurrent(), t);
   bool inHours = (InpStartHour <= InpEndHour) ? (t.hour >= InpStartHour && t.hour < InpEndHour)
                                               : (t.hour >= InpStartHour || t.hour < InpEndHour);
   if(!inHours) return false;
   if(InpFridayFilter && t.day_of_week == 5 && t.hour >= InpFridayCutHour) return false;
   return true;
  }

//+------------------------------------------------------------------+
bool CanTradeNow()
  {
   if(!TradeAllowed()) return false;
   long mode = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE);
   if(mode == SYMBOL_TRADE_MODE_DISABLED || mode == SYMBOL_TRADE_MODE_CLOSEONLY) return false;
   if(InpMaxSpreadPts > 0 && SpreadCents() > InpMaxSpreadPts) return false;
   return true;
  }

// spread in cents of price (broker-independent: 2- or 3-digit gold quotes give the same number)
double SpreadCents() { return (SymbolInfoDouble(_Symbol, SYMBOL_ASK) - SymbolInfoDouble(_Symbol, SYMBOL_BID)) / 0.01; }

//+------------------------------------------------------------------+
//| Fresh Donchian breakout in regime direction (closed bars only)    |
//| If a temporary condition (spread, trading disabled, news) blocks  |
//| the entry, g_entryRetry makes OnTick try again within the bar.    |
//+------------------------------------------------------------------+
void CheckEntry(double atr, int regime)
  {
   g_entryRetry = false;
   if(regime == 0) return;
   // direction limits are applied through upOk / dnOk below (regime 2 = both directions allowed)
   if(g_tradesToday >= InpMaxTradesPerDay) return;
   if(!EntryWindowOpen()) return;
   if(!CanTradeNow()) { g_entryRetry = true; return; }

   double c1 = iClose(_Symbol, SIGNAL_TF, 1);
   double c2 = iClose(_Symbol, SIGNAL_TF, 2);
   // channel of the N bars BEFORE the signal bar, and before the previous bar (freshness check)
   int iHH1 = iHighest(_Symbol, SIGNAL_TF, MODE_HIGH, InpDonchian, 2);
   int iLL1 = iLowest (_Symbol, SIGNAL_TF, MODE_LOW,  InpDonchian, 2);
   int iHH2 = iHighest(_Symbol, SIGNAL_TF, MODE_HIGH, InpDonchian, 3);
   int iLL2 = iLowest (_Symbol, SIGNAL_TF, MODE_LOW,  InpDonchian, 3);
   if(iHH1 < 0 || iLL1 < 0 || iHH2 < 0 || iLL2 < 0) return;
   double hh1 = iHigh(_Symbol, SIGNAL_TF, iHH1), ll1 = iLow(_Symbol, SIGNAL_TF, iLL1);
   double hh2 = iHigh(_Symbol, SIGNAL_TF, iHH2), ll2 = iLow(_Symbol, SIGNAL_TF, iLL2);

   bool upOk = (regime == 1 || regime == 2) && InpDirection != DIR_SHORT_ONLY;
   bool dnOk = (regime == -1 || regime == 2) && InpDirection != DIR_LONG_ONLY;
   bool longSig  = upOk && c1 > hh1 && c2 <= hh2;
   bool shortSig = dnOk && c1 < ll1 && c2 >= ll2;
   if(!longSig && !shortSig) return;

   //--- the daily trend must be strong enough
   if(InpMinDailyADX > 0.0)
     {
      double adx = DailyADX();
      if(adx <= 0.0) { g_entryRetry = true; return; }   // daily ADX not ready yet: retry within the bar
      if(adx < InpMinDailyADX) return;
     }

   string newsName;
   if(NewsBlocked(newsName))
     {
      if(!g_newsLogged) PrintFormat("%s signal waiting: inside news window (%s)", longSig ? "BUY" : "SELL", newsName);
      g_newsLogged = true;
      g_entryRetry = true;
      return;
     }

   // never take the same breakout twice (e.g. stopped out, then the EA restarted within the same bar)
   if(EnteredSince(iTime(_Symbol, SIGNAL_TF, 0))) return;

   ENUM_ORDER_TYPE type = longSig ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double price = longSig ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double riskDist = atr * InpSLATR;
   double minDist  = StopsMinDistance();
   if(riskDist < minDist) riskDist = minDist;

   double sl = NormPrice(longSig ? price - riskDist : price + riskDist);   // no fixed target: winners run

   double lots = LotsForRisk(type, price, sl);
   if(lots <= 0.0) { Print("Entry skipped: risk-based lot below broker minimum or margin insufficient"); return; }

   bool ok = longSig ? g_trade.Buy(lots, _Symbol, 0.0, sl, 0.0, ORDER_COMMENT)
                     : g_trade.Sell(lots, _Symbol, 0.0, sl, 0.0, ORDER_COMMENT);
   uint rc = g_trade.ResultRetcode();
   if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED || rc == TRADE_RETCODE_DONE_PARTIAL))
     {
      g_tradesToday++;
      // remember the initial risk distance (actual fill to stop) for breakeven / R logic
      double fill  = g_trade.ResultPrice();
      double risk0 = (fill > 0.0) ? MathAbs(fill - sl) : riskDist;
      if(risk0 <= 0.0) risk0 = riskDist;
      ulong posId = 0;
      ulong deal = g_trade.ResultDeal();
      if(deal > 0 && HistoryDealSelect(deal)) posId = (ulong)HistoryDealGetInteger(deal, DEAL_POSITION_ID);
      if(posId == 0) posId = g_trade.ResultOrder();
      if(posId > 0) GlobalVariableSet(RiskKey(posId), risk0);   // if missing, BreakevenTick rebuilds it from the stop
      PrintFormat("%s %.2f lots @%.2f SL %.2f (ATR %.2f, risk %.2f%%)",
                  longSig ? "BUY" : "SELL", lots, fill, sl, atr, InpRiskPct);
     }
   else
     {
      PrintFormat("Order failed: retcode %u (%s)", rc, g_trade.ResultRetcodeDescription());
      // temporary rejections: try again within the bar (TIMEOUT excluded - the order may still have filled)
      if(rc == TRADE_RETCODE_REQUOTE || rc == TRADE_RETCODE_PRICE_CHANGED || rc == TRADE_RETCODE_PRICE_OFF ||
         rc == TRADE_RETCODE_CONNECTION || rc == TRADE_RETCODE_TOO_MANY_REQUESTS)
         g_entryRetry = true;
     }
  }

// true if this EA opened a position on this symbol at or after 'from'
bool EnteredSince(datetime from)
  {
   if(from <= 0 || !HistorySelect(from, TimeCurrent() + 60)) return false;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--)
     {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0 || HistoryDealGetString(d, DEAL_SYMBOL) != _Symbol || (ulong)HistoryDealGetInteger(d, DEAL_MAGIC) != InpMagic) continue;
      if(HistoryDealGetInteger(d, DEAL_ENTRY) == DEAL_ENTRY_IN && (datetime)HistoryDealGetInteger(d, DEAL_TIME) >= from) return true;
     }
   return false;
  }

//+------------------------------------------------------------------+
//| Trailing, breakeven, regime flip, time exit                       |
//+------------------------------------------------------------------+
void ManagePositions(double atr, int regime)
  {
   if(!TradeAllowed()) return;      // Algo Trading off: every request would just fail
   double minDist = StopsMinDistance();
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(!g_pos.SelectByIndex(i)) continue;
      if(g_pos.Symbol() != _Symbol || g_pos.Magic() != InpMagic) continue;

      ulong  ticket = g_pos.Ticket();
      ulong  pid    = g_pos.Identifier();
      bool   isLong = (g_pos.PositionType() == POSITION_TYPE_BUY);
      double curSL  = g_pos.StopLoss();
      double curTP  = g_pos.TakeProfit();
      double bid    = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double ask    = SymbolInfoDouble(_Symbol, SYMBOL_ASK);

      //--- regime flip exit
      if(InpExitOnRegimeFlip && ((isLong && regime == -1) || (!isLong && regime == 1)))
        {
         if(g_trade.PositionClose(ticket)) { Print("Closed on D1 regime flip #", ticket); GlobalVariableDel(RiskKey(pid)); GlobalVariableDel(RiskKey(pid) + "M"); }
         else PrintFormat("Regime-flip close failed #%I64u: %u", ticket, g_trade.ResultRetcode());
         continue;
        }

      //--- time exit
      int barsHeld = iBarShift(_Symbol, SIGNAL_TF, g_pos.Time(), false);
      if(InpMaxHoldBars > 0 && barsHeld >= InpMaxHoldBars)
        {
         if(g_trade.PositionClose(ticket)) { Print("Closed on max hold time #", ticket); GlobalVariableDel(RiskKey(pid)); GlobalVariableDel(RiskKey(pid) + "M"); }
         else PrintFormat("Time-exit close failed #%I64u: %u", ticket, g_trade.ResultRetcode());
         continue;
        }

      double newSL = curSL;   // breakeven and profit lock are handled every tick in BreakevenTick()

      //--- chandelier trail from extreme since entry (closed bars)
      if(InpTrailATR > 0.0 && barsHeld >= 1)
        {
         if(isLong)
           {
            int ih = iHighest(_Symbol, SIGNAL_TF, MODE_HIGH, barsHeld, 1);
            if(ih >= 0)
              {
               double ch = iHigh(_Symbol, SIGNAL_TF, ih) - atr * InpTrailATR;
               newSL = MathMax(newSL, ch);
              }
           }
         else
           {
            int il = iLowest(_Symbol, SIGNAL_TF, MODE_LOW, barsHeld, 1);
            if(il >= 0)
              {
               double ch = iLow(_Symbol, SIGNAL_TF, il) + atr * InpTrailATR;
               newSL = (newSL == 0.0) ? ch : MathMin(newSL, ch);
              }
           }
        }

      newSL = NormPrice(newSL);
      //--- only tighten, respect stops level, avoid no-op modifications
      bool improve = isLong ? (newSL > curSL + _Point) : (curSL == 0.0 || newSL < curSL - _Point);
      if(!improve || newSL <= 0.0) continue;
      if(isLong  && bid - newSL < minDist) continue;
      if(!isLong && newSL - ask < minDist) continue;
      if(!g_trade.PositionModify(ticket, newSL, curTP))
         PrintFormat("Modify failed #%I64u: %u %s", ticket, g_trade.ResultRetcode(), g_trade.ResultRetcodeDescription());
     }
  }

//+------------------------------------------------------------------+
void CloseAll(string why)
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(!g_pos.SelectByIndex(i)) continue;
      if(g_pos.Symbol() != _Symbol || g_pos.Magic() != InpMagic) continue;
      ulong id = g_pos.Identifier();
      if(g_trade.PositionClose(g_pos.Ticket())) { GlobalVariableDel(RiskKey(id)); GlobalVariableDel(RiskKey(id) + "M"); }
      else PrintFormat("Close (%s) failed: %u %s", why, g_trade.ResultRetcode(), g_trade.ResultRetcodeDescription());
     }
  }

//+------------------------------------------------------------------+
//| Risk-based lot size using OrderCalcProfit (no tick-value guess)   |
//+------------------------------------------------------------------+
double LotsForRisk(ENUM_ORDER_TYPE type, double entry, double sl)
  {
   double riskMoney = AccountInfoDouble(ACCOUNT_EQUITY) * InpRiskPct / 100.0;
   double pl = 0.0;
   if(!OrderCalcProfit(type, _Symbol, 1.0, entry, sl, pl)) return 0.0;
   double lossPerLot = MathAbs(pl);
   if(lossPerLot <= 0.0) return 0.0;

   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double vlim = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_LIMIT);
   if(step <= 0.0) step = 0.01;

   double lots = riskMoney / lossPerLot;
   lots = MathFloor(lots / step + 1e-8) * step;
   lots = MathMin(lots, MathMin(vmax, InpMaxLot));
   if(vlim > 0.0) lots = MathMin(lots, vlim);
   lots = MathFloor(lots / step + 1e-8) * step;   // caps may not be multiples of the volume step
   if(lots < vmin - 1e-10) return 0.0;      // never force min lot (would exceed risk)

   double freeM = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double margin = 0.0;
   while(lots >= vmin - 1e-10)
     {
      if(!OrderCalcMargin(type, _Symbol, lots, entry, margin)) return 0.0;
      if(margin <= freeM * InpMaxMarginUse / 100.0) break;
      lots -= step;
     }
   if(lots < vmin - 1e-10) return 0.0;
   int digits = (int)MathMax(0, MathRound(-MathLog10(step)));
   return NormalizeDouble(lots, digits);
  }

//+------------------------------------------------------------------+
double StopsMinDistance()
  {
   long lvl = MathMax(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL),
                      SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL));
   double spread = SymbolInfoDouble(_Symbol, SYMBOL_ASK) - SymbolInfoDouble(_Symbol, SYMBOL_BID);
   return (lvl + 5) * _Point + spread;
  }

double NormPrice(double p)
  {
   double ts = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(ts <= 0.0) return NormalizeDouble(p, _Digits);
   return NormalizeDouble(MathRound(p / ts) * ts, _Digits);
  }

string RiskKey(ulong posId) { return StringFormat("GTG_%I64d_%I64u_%I64u_R", AccountInfoInteger(ACCOUNT_LOGIN), InpMagic, posId); }

// remove per-trade values left behind by positions that no longer exist (e.g. closed while the EA was off)
void CleanStaleKeys()
  {
   string pre = StringFormat("GTG_%I64d_%I64u_", AccountInfoInteger(ACCOUNT_LOGIN), InpMagic);
   for(int i = GlobalVariablesTotal() - 1; i >= 0; i--)
     {
      string n = GlobalVariableName(i);
      if(StringFind(n, pre) != 0) continue;
      string rest = StringSubstr(n, StringLen(pre));                 // "<pid>_R" or "<pid>_RM"
      int us = StringFind(rest, "_");
      if(us <= 0) continue;
      ulong pid = (ulong)StringToInteger(StringSubstr(rest, 0, us));
      if(pid > 0 && !PositionSelectByTicket(pid)) GlobalVariableDel(n);
     }
  }

//+------------------------------------------------------------------+
//| Daily ADX(14) of the last CLOSED daily bar (0 if not ready)       |
//+------------------------------------------------------------------+
double DailyADX()
  {
   if(g_hADXD1 == INVALID_HANDLE) return 0.0;
   double b[];
   if(CopyBuffer(g_hADXD1, 0, 1, 1, b) != 1) return 0.0;
   return b[0];
  }

//+------------------------------------------------------------------+
//| Breakeven checked on EVERY tick (not only at the H1 close), so a  |
//| trade that reaches the trigger inside a candle and then reverses  |
//| is protected. Stop moves to entry + current spread.               |
//+------------------------------------------------------------------+
void BreakevenTick()
  {
   if(InpBreakevenR <= 0.0 && InpLockGapR <= 0.0) return;
   if(!TradeAllowed()) return;                                     // Algo Trading off: avoid an error per tick
   if(g_modFailAt > 0 && TimeCurrent() - g_modFailAt < 10) return; // after a rejected change wait 10 s
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0) return;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(!g_pos.SelectByIndex(i)) continue;
      if(g_pos.Symbol() != _Symbol || g_pos.Magic() != InpMagic) continue;
      bool   isLong = (g_pos.PositionType() == POSITION_TYPE_BUY);
      double open   = g_pos.PriceOpen(), cur = g_pos.StopLoss();
      string rk = RiskKey(g_pos.Identifier());
      double risk = GlobalVariableCheck(rk) ? GlobalVariableGet(rk) : 0.0;
      if(risk <= 0.0)
        {
         // stored risk lost (GV deleted / expired, or the position id was unknown at entry):
         // rebuild it from the stop while that stop is still on the losing side of the entry
         double d = isLong ? open - cur : cur - open;
         if(cur <= 0.0 || d <= 0.0) continue;
         risk = d;
         GlobalVariableSet(rk, risk);
        }
      double fav    = isLong ? bid - open : open - ask;

      //--- best price reached so far (in price distance from entry), kept per position
      string mk  = rk + "M";
      double mfe = GlobalVariableCheck(mk) ? GlobalVariableGet(mk) : 0.0;
      if(fav > mfe) { mfe = fav; GlobalVariableSet(mk, mfe); }

      double target = cur;
      //--- 1) breakeven once the trade reaches +BreakevenR
      if(InpBreakevenR > 0.0 && mfe >= risk * InpBreakevenR)
        {
         double be = open + (isLong ? 1.0 : -1.0) * (ask - bid);
         target = isLong ? MathMax(target, be) : (target == 0.0 ? be : MathMin(target, be));
        }
      //--- 2) profit lock: stop follows the best price at a fixed gap of LockGapR x initial risk
      if(InpLockGapR > 0.0)
        {
         double lockR = mfe / risk - InpLockGapR;
         if(lockR > 0.0)
           {
            double lk = open + (isLong ? 1.0 : -1.0) * lockR * risk;
            target = isLong ? MathMax(target, lk) : (target == 0.0 ? lk : MathMin(target, lk));
           }
        }
      target = NormPrice(target);
      double minStep = MathMax(_Point, 0.05 * risk);              // avoid spamming tiny modifications
      bool   better  = isLong ? (target > cur + minStep) : (cur == 0.0 || target < cur - minStep);
      if(!better) continue;
      bool   roomOk  = isLong ? (bid - target >= StopsMinDistance()) : (target - ask >= StopsMinDistance());
      if(!roomOk) continue;
      if(!g_trade.PositionModify(g_pos.Ticket(), target, g_pos.TakeProfit()))
        {
         g_modFailAt = TimeCurrent();
         PrintFormat("Stop update failed #%I64u: %u %s", g_pos.Ticket(), g_trade.ResultRetcode(), g_trade.ResultRetcodeDescription());
        }
      else g_modFailAt = 0;
     }
  }

//+------------------------------------------------------------------+
//| Deposits / withdrawals made while the EA was not running (MT5     |
//| closed, weekend, EA removed): shift the drawdown baseline so a    |
//| withdrawal is never mistaken for a trading loss.                   |
//+------------------------------------------------------------------+
void CatchUpBalanceOps()
  {
   if(MQLInfoInteger(MQL_TESTER) || !GlobalVariableCheck(g_gvBalChk)) return;
   datetime from = (datetime)GlobalVariableGet(g_gvBalChk);
   datetime to   = TimeTradeServer() + 60;
   if(from <= 0 || !HistorySelect(from, to)) return;
   double sum = 0.0;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--)
     {
      ulong d = HistoryDealGetTicket(i);
      if(d == 0 || !IsCashOp(HistoryDealGetInteger(d, DEAL_TYPE))) continue;
      if((datetime)HistoryDealGetInteger(d, DEAL_TIME) <= from) continue;
      sum += HistoryDealGetDouble(d, DEAL_PROFIT);
     }
   if(sum != 0.0)
     {
      GlobalVariableSet(g_gvPeak, MathMax(0.0, GlobalVariableGet(g_gvPeak) + sum));
      PrintFormat("Balance operations while the EA was off: %.2f - drawdown baseline adjusted", sum);
     }
   GlobalVariableSet(g_gvBalChk, (double)TimeTradeServer());
  }

//+------------------------------------------------------------------+
//| News filter: blocks NEW entries around high-impact events.        |
//| The MT5 economic calendar is not available in the Strategy        |
//| Tester, so the filter only works on demo/live accounts.           |
//+------------------------------------------------------------------+
bool NewsActive() { return InpNewsFilter && !MQLInfoInteger(MQL_TESTER); }

void NewsRefresh()
  {
   if(!NewsActive()) return;
   datetime now = TimeTradeServer();
   if(g_newsLoaded > 0 && now - g_newsLoaded < 300) return;   // reload every 5 minutes
   g_newsLoaded = now;

   MqlCalendarValue vals[];
   ResetLastError();
   if(!CalendarValueHistory(vals, now - 86400, now + 7 * 86400, NULL, InpNewsCurrency))
     {
      // a list loaded in the last 24 h still covers the coming days: keep using it
      bool keep = (g_newsGoodAt > 0 && now - g_newsGoodAt < 86400);
      if(!keep && !g_newsWarned)
        {
         PrintFormat("News filter: calendar unavailable (error %d) - entries are NOT news-filtered", GetLastError());
         g_newsWarned = true;
        }
      g_newsOk = keep;
      return;
     }
   g_newsWarned = false;
   g_newsGoodAt = now;
   ArrayResize(g_newsTimes, 0);
   ArrayResize(g_newsNames, 0);
   for(int i = 0; i < ArraySize(vals); i++)
     {
      MqlCalendarEvent ev;
      if(!CalendarEventById(vals[i].event_id, ev)) continue;
      if(ev.importance != CALENDAR_IMPORTANCE_HIGH) continue;
      int k = ArraySize(g_newsTimes);
      ArrayResize(g_newsTimes, k + 1);
      ArrayResize(g_newsNames, k + 1);
      g_newsTimes[k] = vals[i].time;
      g_newsNames[k] = ev.name;
     }
   g_newsOk = true;
  }

// true when "now" is inside [event - before, event + after] of any high-impact event
bool NewsBlocked(string &name)
  {
   name = "";
   if(!NewsActive()) return false;
   NewsRefresh();
   if(!g_newsOk) return false;
   datetime now = TimeTradeServer();
   for(int i = 0; i < ArraySize(g_newsTimes); i++)
      if(now >= g_newsTimes[i] - InpNewsBefore * 60 && now <= g_newsTimes[i] + InpNewsAfter * 60)
        { name = g_newsNames[i]; return true; }
   return false;
  }


//+------------------------------------------------------------------+
//| On-chart dashboard (display only - never affects trading logic)  |
//+------------------------------------------------------------------+
#define D_W        260
#define D_PAD      14
#define D_ROW      19
#define D_H_FULL   504   // expanded panel height (header 54 + sections 112+66+142+106 + footer 24)
#define C_BG       C'16,20,27'
#define C_HEAD     C'23,28,37'
#define C_LINE     C'40,47,60'
#define C_TEXT     C'232,236,242'
#define C_MUTED    C'128,138,154'
#define C_GOLD     C'212,175,55'
#define C_GREEN    C'38,194,129'
#define C_RED      C'239,83,80'
#define C_AMBER    C'255,179,0'
#define C_TRACK    C'34,40,52'

void DRect(string id, int x, int y, int w, int h, color bg, color border)
  {
   string n = DP + id;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, n, OBJPROP_BACK, false);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, MathMax(w, 0));
   ObjectSetInteger(0, n, OBJPROP_YSIZE, MathMax(h, 0));
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, n, OBJPROP_COLOR, border);
  }

void DText(string id, int x, int y, string txt, color c, int size = 9, string font = "Segoe UI",
           ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER)
  {
   string n = DP + id;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, n, OBJPROP_BACK, false);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, anchor);
   ObjectSetString (0, n, OBJPROP_TEXT, txt);
   ObjectSetString (0, n, OBJPROP_FONT, font);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
  }

void DButton(string id, int x, int y, int w, int h, string txt)
  {
   string n = DP + id;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetString (0, n, OBJPROP_FONT, "Segoe UI Semibold");
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
      ObjectSetString (0, n, OBJPROP_TOOLTIP, "Collapse / expand");
      ObjectSetInteger(0, n, OBJPROP_ZORDER, 100);   // above the watermark for clicks
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, C_TRACK);
   ObjectSetInteger(0, n, OBJPROP_BORDER_COLOR, C_LINE);
   ObjectSetInteger(0, n, OBJPROP_COLOR, C_TEXT);
   ObjectSetInteger(0, n, OBJPROP_STATE, false);
   ObjectSetString (0, n, OBJPROP_TEXT, txt);
  }

void DashDestroy() { ObjectsDeleteAll(0, DP); ChartRedraw(0); }

//+------------------------------------------------------------------+
//| Chart style: green / red candles while the EA is attached         |
//| (the chart's own colours are restored when the EA is removed)     |
//+------------------------------------------------------------------+
long g_csSaved[6];
bool g_csDone = false;

void ChartStyleApply()
  {
   if(!InpChartColors) return;
   g_csSaved[0] = ChartGetInteger(0, CHART_COLOR_CANDLE_BULL);
   g_csSaved[1] = ChartGetInteger(0, CHART_COLOR_CANDLE_BEAR);
   g_csSaved[2] = ChartGetInteger(0, CHART_COLOR_CHART_UP);
   g_csSaved[3] = ChartGetInteger(0, CHART_COLOR_CHART_DOWN);
   g_csSaved[4] = ChartGetInteger(0, CHART_COLOR_CHART_LINE);
   g_csSaved[5] = ChartGetInteger(0, CHART_MODE);
   g_csDone = true;
   ChartSetInteger(0, CHART_MODE, CHART_CANDLES);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, C'38,166,91');
   ChartSetInteger(0, CHART_COLOR_CHART_UP,    C'38,166,91');
   ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, C'229,57,53');
   ChartSetInteger(0, CHART_COLOR_CHART_DOWN,  C'229,57,53');
   ChartSetInteger(0, CHART_COLOR_CHART_LINE,  C'38,166,91');
  }

void ChartStyleRestore()
  {
   if(!g_csDone) return;
   ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, g_csSaved[0]);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, g_csSaved[1]);
   ChartSetInteger(0, CHART_COLOR_CHART_UP,    g_csSaved[2]);
   ChartSetInteger(0, CHART_COLOR_CHART_DOWN,  g_csSaved[3]);
   ChartSetInteger(0, CHART_COLOR_CHART_LINE,  g_csSaved[4]);
   ChartSetInteger(0, CHART_MODE,              g_csSaved[5]);
   g_csDone = false;
  }

//+------------------------------------------------------------------+
//| Watermark "GTG by AAT" drawn behind the candles (semi-transparent)|
//| GTG in gold; AAT in black with a thin gold edge so it is visible  |
//| on dark chart backgrounds too.                                    |
//+------------------------------------------------------------------+
CCanvas g_wm;
bool    g_wmOn = false;
int     g_wmW = 0, g_wmH = 0;

void WmDestroy() { if(g_wmOn) { g_wm.Destroy(); g_wmOn = false; } }

void WmDraw(bool force)
  {
   if(!InpWatermark) return;
   int w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS), h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(w < 100 || h < 100) return;
   if(!force && g_wmOn && w == g_wmW && h == g_wmH) return;
   WmDestroy();
   if(!g_wm.CreateBitmapLabel(0, 0, "GTG_WM", 0, 0, w, h, COLOR_FORMAT_ARGB_NORMALIZE)) return;
   g_wmOn = true; g_wmW = w; g_wmH = h;
   ObjectSetInteger(0, "GTG_WM", OBJPROP_BACK, true);
   ObjectSetInteger(0, "GTG_WM", OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, "GTG_WM", OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, "GTG_WM", OBJPROP_ZORDER, -100);
   ObjectSetString (0, "GTG_WM", OBJPROP_TOOLTIP, "\n");
   g_wm.Erase(0);

   int big = (int)MathMax(36, MathMin(w / 5, h / 3));           // "GTG" letter height in pixels
   int sml = (int)MathMax(16, big * 0.36);                       // "by AAT" letter height
   int cx = w / 2, cy = h / 2 - big / 6;
   uint gold    = ColorToARGB(C'212,175,55', 70);
   uint goldEdge= ColorToARGB(C'212,175,55', 110);
   uint black   = ColorToARGB(clrBlack, 200);

   g_wm.FontSet("Arial Black", -big * 10);
   g_wm.TextOut(cx, cy, "GTG", gold, TA_CENTER | TA_VCENTER);

   g_wm.FontSet("Segoe UI Semibold", -sml * 10);
   int byW = g_wm.TextWidth("by "), aatW = g_wm.TextWidth("AAT");
   int lx = cx - (byW + aatW) / 2, ly = cy + big / 2 + sml / 2 + 4;
   g_wm.TextOut(lx, ly, "by ", gold, TA_LEFT | TA_VCENTER);
   int ax = lx + byW;
   for(int dx = -1; dx <= 1; dx++)                                // thin gold edge around "AAT"
      for(int dy = -1; dy <= 1; dy++)
         if(dx != 0 || dy != 0) g_wm.TextOut(ax + dx, ly + dy, "AAT", goldEdge, TA_LEFT | TA_VCENTER);
   g_wm.TextOut(ax, ly, "AAT", black, TA_LEFT | TA_VCENTER);
   g_wm.Update();
  }

string FmtNum(double v, int digits = 2)
  {
   v = NormalizeDouble(v, digits);                   // so -0.001 prints as 0.00, not -0.00
   string s = DoubleToString(MathAbs(v), digits);
   int dot = StringFind(s, ".");
   string ip = (dot >= 0) ? StringSubstr(s, 0, dot) : s;
   string fp = (dot >= 0) ? StringSubstr(s, dot) : "";
   string out = "";
   int len = StringLen(ip);
   for(int i = 0; i < len; i++)
     {
      if(i > 0 && (len - i) % 3 == 0) out += ",";
      out += StringSubstr(ip, i, 1);
     }
   return (v < 0 ? "-" : "") + out + fp;
  }

string FmtSigned(double v, int digits = 2) { return (v > 0 ? "+" : "") + FmtNum(v, digits); }
color  PnlColor(double v) { return v > 0.005 ? C_GREEN : (v < -0.005 ? C_RED : C_TEXT); }

// section title + divider; returns y of first row
int DSection(string id, int x, int y, string title)
  {
   DText(id + "_t", x + D_PAD, y, title, C_GOLD, 8, "Segoe UI Semibold");
   DRect(id + "_l", x + D_PAD, y + 17, D_W - 2 * D_PAD, 1, C_LINE, C_LINE);
   return y + 24;
  }

void DRow(string id, int x, int y, string key, string val, color vc)
  {
   DText(id + "_k", x + D_PAD, y, key, C_MUTED, 9);
   DText(id + "_v", x + D_W - D_PAD, y, val, vc, 9, "Segoe UI Semibold", ANCHOR_RIGHT_UPPER);
  }

// thin progress bar, frac 0..1
void DBar(string id, int x, int y, double frac)
  {
   frac = MathMax(0.0, MathMin(1.0, frac));
   int w = D_W - 2 * D_PAD;
   color c = frac < 0.5 ? C_GREEN : (frac < 0.8 ? C_AMBER : C_RED);
   DRect(id + "_bg", x + D_PAD, y, w, 4, C_TRACK, C_TRACK);
   DRect(id + "_fg", x + D_PAD, y, (int)MathRound(w * frac), 4, c, c);
  }

void DashUpdate(bool force)
  {
   if(!g_dashOn) return;

   //--- collapse button: read its pressed state (works in the Strategy Tester too)
   string bn = DP + "btn";
   if(ObjectFind(0, bn) >= 0 && ObjectGetInteger(0, bn, OBJPROP_STATE) != 0)
     {
      ObjectSetInteger(0, bn, OBJPROP_STATE, false);
      uint tnow = GetTickCount();
      if(tnow - g_dashToggleMs > 400)                              // debounce: one click = one toggle
        {
         g_dashToggleMs  = tnow;
         g_dashCollapsed = !g_dashCollapsed;
         PrintFormat("Dashboard %s", g_dashCollapsed ? "collapsed" : "expanded");
         ObjectsDeleteAll(0, DP);
        }
      force = true;
     }

   uint now = GetTickCount();
   if(!force && now - g_dashLastMs < 250) return;
   g_dashLastMs = now;
   WmDraw(false);                                                // redraw watermark if the chart was resized

   int x = InpPanelX, y0 = InpPanelY;
   string tfName = StringSubstr(EnumToString(SIGNAL_TF), 7);

   //--- status
   bool halted  = GlobalVariableCheck(g_gvHalt) && GlobalVariableGet(g_gvHalt) > 0.5;
   bool algoOff = !MQLInfoInteger(MQL_TESTER) &&
                  (!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) || !MQLInfoInteger(MQL_TRADE_ALLOWED));
   int  nPos = CountPositions();
   string newsNow;
   bool newsBlock = NewsBlocked(newsNow);
   string st; color sc;
   if(halted)                  { st = "HALTED";   sc = C_RED;   }
   else if(g_dayBlocked)       { st = "PAUSED";   sc = C_AMBER; }
   else if(algoOff)            { st = "ALGO OFF"; sc = C_AMBER; }
   else if(nPos > 0)           { st = "IN TRADE"; sc = C_GOLD;  }
   else if(newsBlock)          { st = "NEWS";     sc = C_AMBER; }
   else if(!EntryWindowOpen()) { st = "STANDBY";  sc = C_MUTED; }
   else                        { st = "ACTIVE";   sc = C_GREEN; }

   //--- frame + header
   DRect("bg", x, y0, D_W, g_dashCollapsed ? 44 : D_H_FULL, C_BG, C_LINE);
   DRect("hd", x, y0, D_W, 44, C_HEAD, C_LINE);
   DRect("acc", x, y0, 3, 44, C_GOLD, C_GOLD);
   DText("title", x + D_PAD, y0 + 6, "GoldTrendGuard", C_TEXT, 11, "Segoe UI Semibold");
   DText("sub", x + D_PAD, y0 + 25, StringFormat("%s  %s  |  v%s", _Symbol, tfName, GTG_VERSION), C_MUTED, 8);
   int pillW = 64, pillX = x + D_W - D_PAD - 22 - 6 - pillW;
   DRect("pill", pillX, y0 + 12, pillW, 20, sc, sc);
   DText("pillt", pillX + pillW / 2, y0 + 22, st, C'14,17,23', 8, "Segoe UI Semibold", ANCHOR_CENTER);
   DButton("btn", x + D_W - D_PAD - 22, y0 + 12, 22, 20, g_dashCollapsed ? "+" : "-");
   if(g_dashCollapsed) { ChartRedraw(0); return; }

   double bal  = AccountInfoDouble(ACCOUNT_BALANCE);
   double eq   = AccountInfoDouble(ACCOUNT_EQUITY);
   double peak = MathMax(GlobalVariableGet(g_gvPeak), eq);
   double dd   = (peak > 0 && eq > 0) ? (peak - eq) / peak * 100.0 : 0.0;
   int y = y0 + 54;

   //--- ACCOUNT  (24 + 4 rows + bar 12 = 112)
   y = DSection("s1", x, y, "ACCOUNT");
   DRow("bal", x, y, "Balance",  FmtNum(bal), C_TEXT);                                 y += D_ROW;
   DRow("eq",  x, y, "Equity",   FmtNum(eq),  C_TEXT);                                 y += D_ROW;
   DRow("fl",  x, y, "Floating", FmtSigned(eq - bal), PnlColor(eq - bal));             y += D_ROW;
   DRow("dd",  x, y, "Drawdown", StringFormat("%.1f%% / %.0f%%", dd, InpMaxDDPct), dd > 0.05 ? C_TEXT : C_MUTED); y += D_ROW;
   DBar("ddb", x, y, InpMaxDDPct > 0 ? dd / InpMaxDDPct : 0.0);                        y += 12;

   //--- TODAY  (24 + 2 rows + 4 = 66)
   y = DSection("s2", x, y, "TODAY");
   double closedPL = g_closedToday;
   DRow("dpl", x, y, "Closed P/L", FmtSigned(closedPL), PnlColor(closedPL));           y += D_ROW;
   DRow("dtr", x, y, "Trades", StringFormat("%d / %d", g_tradesToday, InpMaxTradesPerDay),
        g_tradesToday >= InpMaxTradesPerDay ? C_AMBER : C_TEXT);                       y += D_ROW + 4;

   //--- MARKET  (24 + 6 rows + 4 = 142)
   y = DSection("s3", x, y, "MARKET");
   string bias = g_dashRegime == 2 ? "BOTH WAYS" : (g_dashRegime > 0 ? "BUY ONLY" : (g_dashRegime < 0 ? "SELL ONLY" : "NO TRADE"));
   color  bc   = g_dashRegime == 2 ? C_TEXT : (g_dashRegime > 0 ? C_GREEN : (g_dashRegime < 0 ? C_RED : C_MUTED));
   if(InpMinDailyADX > 0.0 && g_dashAdx > 0.0 && g_dashAdx < InpMinDailyADX && g_dashRegime != 0) { bias = "WEAK TREND"; bc = C_AMBER; }
   double d1c = iClose(_Symbol, PERIOD_D1, 1), d1n = iClose(_Symbol, PERIOD_D1, 1 + InpMomentumDays);
   double smaB[]; double sma = (g_hMA != INVALID_HANDLE && CopyBuffer(g_hMA, 0, 1, 1, smaB) == 1) ? smaB[0] : 0.0;
   double pS = (sma > 0 && d1c > 0) ? (d1c / sma - 1.0) * 100.0 : 0.0;
   double pM = (d1n > 0 && d1c > 0) ? (d1c / d1n - 1.0) * 100.0 : 0.0;
   string ses = EntryWindowOpen() ? "OPEN" : "CLOSED";
   color  sesC = EntryWindowOpen() ? C_GREEN : C_MUTED;
   if(newsBlock) { ses = "NEWS"; sesC = C_AMBER; }
   else if(NewsActive() && !g_newsOk && g_newsLoaded > 0) { ses += " (NO NEWS DATA)"; sesC = C_AMBER; }
   DRow("tr",  x, y, "Bias", bias, bc);                                                y += D_ROW;
   DRow("sma", x, y, StringFormat("vs %dD avg", InpRegimeMA), sma > 0 ? StringFormat("%+.1f%%", pS) : "-", pS >= 0 ? C_GREEN : C_RED); y += D_ROW;
   DRow("mom", x, y, StringFormat("%dD change", InpMomentumDays), d1n > 0 ? StringFormat("%+.1f%%", pM) : "-", pM >= 0 ? C_GREEN : C_RED); y += D_ROW;
   DRow("adx", x, y, "ADX", g_dashAdx > 0 ? StringFormat("%.0f", g_dashAdx) : "-",
        (InpMinDailyADX > 0 && g_dashAdx < InpMinDailyADX) ? C_AMBER : C_TEXT);        y += D_ROW;
   double sprC = SpreadCents();
   DRow("spr", x, y, "Spread", StringFormat("%.0f c", sprC), (InpMaxSpreadPts > 0 && sprC > InpMaxSpreadPts) ? C_RED : C_TEXT); y += D_ROW;
   DRow("ses", x, y, "Session", ses, sesC);                                            y += D_ROW + 4;

   //--- POSITION  (24 + 4 rows + 6 = 106)
   y = DSection("s4", x, y, "POSITION");
   string side = "FLAT", ent = "-", stp = "-", pnl = "-";
   color sideC = C_MUTED, pnlC = C_MUTED;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(!g_pos.SelectByIndex(i) || g_pos.Symbol() != _Symbol || g_pos.Magic() != InpMagic) continue;
      bool isLong = g_pos.PositionType() == POSITION_TYPE_BUY;
      side  = StringFormat("%s %.2f", isLong ? "BUY" : "SELL", g_pos.Volume());
      sideC = isLong ? C_GREEN : C_RED;
      ent   = DoubleToString(g_pos.PriceOpen(), _Digits);
      stp   = g_pos.StopLoss() > 0 ? DoubleToString(g_pos.StopLoss(), _Digits) : "-";
      double p = g_pos.Profit() + g_pos.Swap();
      pnl  = FmtSigned(p); pnlC = PnlColor(p);
      string rk = RiskKey(g_pos.Identifier());
      double risk = GlobalVariableCheck(rk) ? GlobalVariableGet(rk) : 0.0;
      if(risk > 0)
        {
         double mv = isLong ? g_pos.PriceCurrent() - g_pos.PriceOpen() : g_pos.PriceOpen() - g_pos.PriceCurrent();
         pnl += StringFormat("  (%+.1fR)", mv / risk);
        }
      break;
     }
   DRow("ps", x, y, "Side",  side, sideC);                                             y += D_ROW;
   DRow("pe", x, y, "Entry", ent, nPos > 0 ? C_TEXT : C_MUTED);         y += D_ROW;
   DRow("pt", x, y, "Stop",  stp, nPos > 0 ? C_TEXT : C_MUTED);                         y += D_ROW;
   DRow("pp", x, y, "P/L",   pnl, pnlC);                                               y += D_ROW + 6;

   //--- footer (24)
   DRect("fl_l", x + D_PAD, y, D_W - 2 * D_PAD, 1, C_LINE, C_LINE);
   DText("ft", x + D_PAD, y + 7, StringFormat("Risk %.1f%%  |  %s  |  %s", InpRiskPct, AccountInfoString(ACCOUNT_CURRENCY),
         TimeToString(TimeCurrent(), TIME_MINUTES)), C_MUTED, 7);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Custom optimisation criterion: rewards PF x RF, penalises DD,     |
//| requires a statistically meaningful number of trades              |
//+------------------------------------------------------------------+
double OnTester()
  {
   double trades = TesterStatistics(STAT_TRADES);
   double profit = TesterStatistics(STAT_PROFIT);
   if(trades < 30 || profit <= 0.0) return 0.0;
   double pf = TesterStatistics(STAT_PROFIT_FACTOR);
   double rf = TesterStatistics(STAT_RECOVERY_FACTOR);
   double dd = TesterStatistics(STAT_EQUITY_DDREL_PERCENT);
   return pf * rf * MathSqrt(trades) / (1.0 + dd / 10.0);
  }
//+------------------------------------------------------------------+
