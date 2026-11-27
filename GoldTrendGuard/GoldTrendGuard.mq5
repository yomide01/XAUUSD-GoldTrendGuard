//+------------------------------------------------------------------+
//|                                              GoldTrendGuard.mq5  |
//|  XAUUSD trend-following Expert Advisor for MetaTrader 5           |
//|                                                                  |
//|  Strategy (evidence-based core, see reports/ in project folder):  |
//|   - Regime filter on D1: close vs SMA(200) + N-day momentum       |
//|   - Entry: fresh Donchian channel breakout on signal TF (H1)      |
//|     in the direction of the regime, on closed bars only           |
//|   - Initial stop: ATR x multiplier; optional fixed R target       |
//|   - Exit: chandelier ATR trail, breakeven, regime-flip exit       |
//|   - Risk: fixed % of equity per trade, one position at a time     |
//|   - Circuit breakers: daily loss limit, max drawdown from peak,   |
//|     spread filter, trading-hours & Friday filters                 |
//|   - NO grid, NO martingale, NO averaging down. Every trade has SL |
//+------------------------------------------------------------------+
#property copyright   "GoldTrendGuard"
#property version     "1.00"
#property description "Trend-following XAUUSD EA: D1 regime filter + H1 Donchian breakout, ATR stops, chandelier trail, hard risk limits. No grid/martingale."

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>

enum ENUM_DIR_MODE
  {
   DIR_BOTH       = 0, // Long and short
   DIR_LONG_ONLY  = 1, // Long only
   DIR_SHORT_ONLY = 2  // Short only
  };

//--- inputs
input group "=== General ==="
input ulong            InpMagic           = 20261127;   // Magic number
input ENUM_TIMEFRAMES  InpSignalTF        = PERIOD_H1;  // Signal timeframe
input ENUM_DIR_MODE    InpDirection       = DIR_BOTH;   // Trade direction
input string           InpComment         = "GTG";      // Order comment
input bool             InpShowPanel       = true;       // Show info panel on chart

input group "=== Risk management ==="
input double           InpRiskPct         = 0.5;        // Risk per trade (% of equity)
input double           InpMaxLot          = 5.0;        // Hard max lot size
input double           InpMaxMarginUse    = 30.0;       // Max % of free margin one trade may use
input double           InpDailyLossPct    = 2.0;       // Daily loss limit % (0=off) -> flat & pause for day
input double           InpMaxDDPct        = 15.0;       // Max drawdown % from equity peak (0=off) -> flat & halt
input int              InpMaxTradesPerDay = 2;          // Max new entries per server day

input group "=== Regime filter (D1) ==="
input int              InpRegimeMA        = 200;        // D1 SMA period (0=off)
input int              InpMomentumDays    = 50;         // D1 momentum lookback days (0=off)

input group "=== Entry ==="
input int              InpDonchian        = 20;     // Donchian breakout lookback (bars)
input int              InpATRPeriod       = 14;         // ATR period (signal TF)
input double           InpMinATRPoints    = 0;          // Min ATR in points to trade (0=off)

input group "=== Exits ==="
input double           InpSLATR           = 2.5;        // Initial stop = ATR x
input double           InpTrailATR        = 4.0;       // Chandelier trail = ATR x (0=off)
input double           InpBreakevenR      = 1.0;        // Move SL to breakeven at +R (0=off)
input double           InpTPR             = 0.0;        // Fixed take profit in R (0=none, let trail run)
input bool             InpExitOnRegimeFlip= true;       // Close when D1 regime flips against position
input int              InpMaxHoldBars     = 600;        // Max holding bars on signal TF (0=off) ~25 trading days on H1

input group "=== Filters ==="
input int              InpMaxSpreadPts    = 60;         // Max spread in points (0=off)
input int              InpStartHour       = 1;          // Entries allowed from hour (server time)
input int              InpEndHour         = 22;         // Entries allowed until hour (server time, exclusive)
input bool             InpFridayFilter    = true;       // Block new entries late Friday
input int              InpFridayCutHour   = 19;         // Friday cut-off hour (server time)
input int              InpSlippagePts     = 30;         // Max slippage (points)

//--- globals
CTrade         g_trade;
CPositionInfo  g_pos;
int            g_hATR      = INVALID_HANDLE;
int            g_hMA       = INVALID_HANDLE;
datetime       g_lastBar   = 0;
int            g_dayKey    = -1;
double         g_dayStartEq= 0.0;
int            g_tradesToday = 0;
bool           g_dayBlocked  = false;
string         g_gvPeak, g_gvHalt;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRiskPct <= 0.0 || InpRiskPct > 5.0)
     { Print("RiskPct must be in (0,5]"); return INIT_PARAMETERS_INCORRECT; }
   if(InpDonchian < 2 || InpATRPeriod < 2 || InpSLATR <= 0.0)
     { Print("Invalid entry/exit parameters"); return INIT_PARAMETERS_INCORRECT; }
   if(InpStartHour < 0 || InpStartHour > 23 || InpEndHour < 0 || InpEndHour > 24)
     { Print("Invalid hour parameters"); return INIT_PARAMETERS_INCORRECT; }

   string s = _Symbol; StringToUpper(s);
   if(StringFind(s, "XAU") < 0 && StringFind(s, "GOLD") < 0)
      Print("WARNING: GoldTrendGuard is designed for XAUUSD/GOLD, attached to ", _Symbol);

   g_hATR = iATR(_Symbol, InpSignalTF, InpATRPeriod);
   if(g_hATR == INVALID_HANDLE) { Print("iATR failed: ", GetLastError()); return INIT_FAILED; }
   if(InpRegimeMA > 0)
     {
      g_hMA = iMA(_Symbol, PERIOD_D1, InpRegimeMA, 0, MODE_SMA, PRICE_CLOSE);
      if(g_hMA == INVALID_HANDLE) { Print("iMA failed: ", GetLastError()); return INIT_FAILED; }
     }

   g_trade.SetExpertMagicNumber(InpMagic);
   g_trade.SetDeviationInPoints(InpSlippagePts);
   g_trade.SetTypeFillingBySymbol(_Symbol);
   g_trade.SetMarginMode();
   g_trade.LogLevel(LOG_LEVEL_ERRORS);

   g_gvPeak = StringFormat("GTG_%s_%I64u_peak", _Symbol, InpMagic);
   g_gvHalt = StringFormat("GTG_%s_%I64u_halt", _Symbol, InpMagic);
   if(MQLInfoInteger(MQL_TESTER)) { GlobalVariableDel(g_gvPeak); GlobalVariableDel(g_gvHalt); }
   if(!GlobalVariableCheck(g_gvPeak)) GlobalVariableSet(g_gvPeak, AccountInfoDouble(ACCOUNT_EQUITY));

   //--- log symbol economics so tick-value anomalies are visible
   double p1 = 0.0, ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(ask > 0 && OrderCalcProfit(ORDER_TYPE_BUY, _Symbol, 1.0, ask, ask + 1.0, p1))
      PrintFormat("%s: digits=%d point=%g contract=%g tickValue=%g tickSize=%g  P/L of 1 lot per $1 move=%.2f %s",
                  _Symbol, _Digits, _Point, SymbolInfoDouble(_Symbol, SYMBOL_TRADE_CONTRACT_SIZE),
                  SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE), SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE),
                  p1, AccountInfoString(ACCOUNT_CURRENCY));
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_hATR != INVALID_HANDLE) IndicatorRelease(g_hATR);
   if(g_hMA  != INVALID_HANDLE) IndicatorRelease(g_hMA);
   Comment("");
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   UpdateDay();
   if(!RiskGuards()) { Panel("HALTED / PAUSED by risk guard"); return; }

   datetime bar = iTime(_Symbol, InpSignalTF, 0);
   if(bar == 0) return;
   if(bar == g_lastBar) return;   // everything below runs once per closed bar
   g_lastBar = bar;

   if(Bars(_Symbol, InpSignalTF) < InpDonchian + InpATRPeriod + 5) return;

   double atr = Atr(1);
   if(atr <= 0.0) return;
   int regime = Regime();          // +1 bull, -1 bear, 0 neutral/unknown

   ManagePositions(atr, regime);

   if(CountPositions() == 0)
      CheckEntry(atr, regime);

   Panel(StringFormat("Regime: %s | ATR: %.2f", regime > 0 ? "BULL" : (regime < 0 ? "BEAR" : "NEUTRAL"), atr));
  }

//+------------------------------------------------------------------+
//| Day rollover & daily loss bookkeeping                             |
//+------------------------------------------------------------------+
void UpdateDay()
  {
   MqlDateTime t; TimeToStruct(TimeCurrent(), t);
   int key = t.year * 1000 + t.day_of_year;
   if(key != g_dayKey)
     {
      g_dayKey      = key;
      g_dayStartEq  = AccountInfoDouble(ACCOUNT_EQUITY);
      g_tradesToday = 0;
      g_dayBlocked  = false;
     }
  }

//+------------------------------------------------------------------+
//| Returns false when trading must stop (positions are flattened)    |
//+------------------------------------------------------------------+
bool RiskGuards()
  {
   if(GlobalVariableCheck(g_gvHalt) && GlobalVariableGet(g_gvHalt) > 0.5) return false;

   double eq   = AccountInfoDouble(ACCOUNT_EQUITY);
   double peak = GlobalVariableGet(g_gvPeak);
   if(eq > peak) { peak = eq; GlobalVariableSet(g_gvPeak, peak); }

   if(InpMaxDDPct > 0.0 && peak > 0.0 && eq <= peak * (1.0 - InpMaxDDPct / 100.0))
     {
      PrintFormat("MAX DRAWDOWN breached: equity %.2f peak %.2f -> closing all & halting", eq, peak);
      CloseAll("maxDD");
      GlobalVariableSet(g_gvHalt, 1.0);
      return false;
     }
   if(g_dayBlocked) return false;
   if(InpDailyLossPct > 0.0 && g_dayStartEq > 0.0 && eq <= g_dayStartEq * (1.0 - InpDailyLossPct / 100.0))
     {
      PrintFormat("DAILY LOSS limit hit: equity %.2f day start %.2f -> closing all, paused until next day", eq, g_dayStartEq);
      CloseAll("dailyDD");
      g_dayBlocked = true;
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
int Regime()
  {
   double c1 = iClose(_Symbol, PERIOD_D1, 1);
   if(c1 <= 0.0) return 0;
   int bull = 0, bear = 0, used = 0;

   if(InpRegimeMA > 0)
     {
      if(BarsCalculated(g_hMA) < InpRegimeMA + 2) return 0;
      double ma[];
      if(CopyBuffer(g_hMA, 0, 1, 1, ma) != 1) return 0;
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
   if(used == 0) return 0;          // filters disabled -> caller treats 0 as "both allowed"? no: neutral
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
   if(!MQLInfoInteger(MQL_TESTER))
     {
      if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) || !MQLInfoInteger(MQL_TRADE_ALLOWED)) return false;
     }
   long mode = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE);
   if(mode == SYMBOL_TRADE_MODE_DISABLED || mode == SYMBOL_TRADE_MODE_CLOSEONLY) return false;
   if(InpMaxSpreadPts > 0 && SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) > InpMaxSpreadPts) return false;
   return true;
  }

//+------------------------------------------------------------------+
//| Fresh Donchian breakout in regime direction (closed bars only)    |
//+------------------------------------------------------------------+
void CheckEntry(double atr, int regime)
  {
   if(regime == 0) return;
   if(InpDirection == DIR_LONG_ONLY  && regime < 0) return;
   if(InpDirection == DIR_SHORT_ONLY && regime > 0) return;
   if(g_tradesToday >= InpMaxTradesPerDay) return;
   if(!EntryWindowOpen() || !CanTradeNow()) return;
   if(InpMinATRPoints > 0 && atr < InpMinATRPoints * _Point) return;

   double c1 = iClose(_Symbol, InpSignalTF, 1);
   double c2 = iClose(_Symbol, InpSignalTF, 2);
   // channel of the N bars BEFORE the signal bar, and before the previous bar (freshness check)
   int iHH1 = iHighest(_Symbol, InpSignalTF, MODE_HIGH, InpDonchian, 2);
   int iLL1 = iLowest (_Symbol, InpSignalTF, MODE_LOW,  InpDonchian, 2);
   int iHH2 = iHighest(_Symbol, InpSignalTF, MODE_HIGH, InpDonchian, 3);
   int iLL2 = iLowest (_Symbol, InpSignalTF, MODE_LOW,  InpDonchian, 3);
   if(iHH1 < 0 || iLL1 < 0 || iHH2 < 0 || iLL2 < 0) return;
   double hh1 = iHigh(_Symbol, InpSignalTF, iHH1), ll1 = iLow(_Symbol, InpSignalTF, iLL1);
   double hh2 = iHigh(_Symbol, InpSignalTF, iHH2), ll2 = iLow(_Symbol, InpSignalTF, iLL2);

   bool longSig  = regime > 0 && c1 > hh1 && c2 <= hh2;
   bool shortSig = regime < 0 && c1 < ll1 && c2 >= ll2;
   if(!longSig && !shortSig) return;

   ENUM_ORDER_TYPE type = longSig ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double price = longSig ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double riskDist = atr * InpSLATR;
   double minDist  = StopsMinDistance();
   if(riskDist < minDist) riskDist = minDist;

   double sl = longSig ? price - riskDist : price + riskDist;
   double tp = 0.0;
   if(InpTPR > 0.0) tp = longSig ? price + riskDist * InpTPR : price - riskDist * InpTPR;
   sl = NormPrice(sl); tp = (tp > 0.0) ? NormPrice(tp) : 0.0;

   double lots = LotsForRisk(type, price, sl);
   if(lots <= 0.0) { Print("Entry skipped: risk-based lot below broker minimum or margin insufficient"); return; }

   bool ok = longSig ? g_trade.Buy(lots, _Symbol, 0.0, sl, tp, InpComment)
                     : g_trade.Sell(lots, _Symbol, 0.0, sl, tp, InpComment);
   uint rc = g_trade.ResultRetcode();
   if(ok && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED || rc == TRADE_RETCODE_DONE_PARTIAL))
     {
      g_tradesToday++;
      // remember the initial risk distance for breakeven / R logic
      ulong posId = 0;
      ulong deal = g_trade.ResultDeal();
      if(deal > 0 && HistoryDealSelect(deal)) posId = (ulong)HistoryDealGetInteger(deal, DEAL_POSITION_ID);
      if(posId == 0) posId = g_trade.ResultOrder();
      GlobalVariableSet(RiskKey(posId), riskDist);
      PrintFormat("%s %.2f lots @%.2f SL %.2f TP %.2f (ATR %.2f, risk %.2f%%)",
                  longSig ? "BUY" : "SELL", lots, g_trade.ResultPrice(), sl, tp, atr, InpRiskPct);
     }
   else
      PrintFormat("Order failed: retcode %u (%s)", rc, g_trade.ResultRetcodeDescription());
  }

//+------------------------------------------------------------------+
//| Trailing, breakeven, regime flip, time exit                       |
//+------------------------------------------------------------------+
void ManagePositions(double atr, int regime)
  {
   double minDist = StopsMinDistance();
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(!g_pos.SelectByIndex(i)) continue;
      if(g_pos.Symbol() != _Symbol || g_pos.Magic() != InpMagic) continue;

      ulong  ticket = g_pos.Ticket();
      bool   isLong = (g_pos.PositionType() == POSITION_TYPE_BUY);
      double open   = g_pos.PriceOpen();
      double curSL  = g_pos.StopLoss();
      double curTP  = g_pos.TakeProfit();
      double bid    = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double ask    = SymbolInfoDouble(_Symbol, SYMBOL_ASK);

      //--- regime flip exit
      if(InpExitOnRegimeFlip && ((isLong && regime < 0) || (!isLong && regime > 0)))
        {
         if(g_trade.PositionClose(ticket)) { Print("Closed on D1 regime flip #", ticket); GlobalVariableDel(RiskKey(g_pos.Identifier())); }
         continue;
        }

      //--- time exit
      int barsHeld = iBarShift(_Symbol, InpSignalTF, g_pos.Time(), false);
      if(InpMaxHoldBars > 0 && barsHeld >= InpMaxHoldBars)
        {
         if(g_trade.PositionClose(ticket)) { Print("Closed on max hold time #", ticket); GlobalVariableDel(RiskKey(g_pos.Identifier())); }
         continue;
        }

      double risk = GlobalVariableCheck(RiskKey(g_pos.Identifier())) ? GlobalVariableGet(RiskKey(g_pos.Identifier()))
                                                                     : atr * InpSLATR;
      double newSL = curSL;

      //--- breakeven (+ small buffer covering spread)
      if(InpBreakevenR > 0.0 && risk > 0.0)
        {
         double buf = (ask - bid);
         if(isLong && bid - open >= risk * InpBreakevenR)  newSL = MathMax(newSL, open + buf);
         if(!isLong && open - ask >= risk * InpBreakevenR) newSL = (newSL == 0.0) ? open - buf : MathMin(newSL, open - buf);
        }

      //--- chandelier trail from extreme since entry (closed bars)
      if(InpTrailATR > 0.0 && barsHeld >= 1)
        {
         if(isLong)
           {
            int ih = iHighest(_Symbol, InpSignalTF, MODE_HIGH, barsHeld, 1);
            if(ih >= 0)
              {
               double ch = iHigh(_Symbol, InpSignalTF, ih) - atr * InpTrailATR;
               newSL = MathMax(newSL, ch);
              }
           }
         else
           {
            int il = iLowest(_Symbol, InpSignalTF, MODE_LOW, barsHeld, 1);
            if(il >= 0)
              {
               double ch = iLow(_Symbol, InpSignalTF, il) + atr * InpTrailATR;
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
      if(g_trade.PositionClose(g_pos.Ticket())) GlobalVariableDel(RiskKey(id));
      else PrintFormat("Close (%s) failed: %u", why, g_trade.ResultRetcode());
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

string RiskKey(ulong posId) { return StringFormat("GTG_%I64u_%I64u_R", InpMagic, posId); }

//+------------------------------------------------------------------+
void Panel(string line)
  {
   if(!InpShowPanel || MQLInfoInteger(MQL_OPTIMIZATION)) return;
   if(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE)) return;
   double eq = AccountInfoDouble(ACCOUNT_EQUITY), peak = GlobalVariableGet(g_gvPeak);
   Comment(StringFormat("GoldTrendGuard v1.00  [%s]\n%s\nEquity: %.2f  Peak: %.2f  DD: %.2f%%\nTrades today: %d/%d  Spread: %d pts  Risk/trade: %.2f%%",
                        _Symbol, line, eq, peak, peak > 0 ? (peak - eq) / peak * 100.0 : 0.0,
                        g_tradesToday, InpMaxTradesPerDay, (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD), InpRiskPct));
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
