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
#property description "RESEARCH BUILD of GoldTrendGuard: same strategy plus per-trade CSV logging and switchable experimental filters/exits (all off by default). For Strategy Tester research only."

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>

enum ENUM_DIR_MODE
  {
   DIR_BOTH       = 0, // Both
   DIR_LONG_ONLY  = 1, // Long Only
   DIR_SHORT_ONLY = 2  // Short Only
  };

//--- inputs (variable names unchanged so existing .set files keep working)
input group "General"
input ulong            InpMagic           = 20261127;   // Magic Number
input ENUM_TIMEFRAMES  InpSignalTF        = PERIOD_H1;  // Timeframe
input ENUM_DIR_MODE    InpDirection       = DIR_BOTH;   // Trade Direction
input string           InpComment         = "GTG";      // Order Comment

input group "Risk Management"
input double           InpRiskPct         = 0.5;        // Risk Per Trade (%)
input double           InpMaxLot          = 5.0;        // Max Lot Size
input double           InpMaxMarginUse    = 30.0;       // Max Margin Use (%)
input double           InpDailyLossPct    = 2.0;        // Daily Loss Limit (%)
input double           InpMaxDDPct        = 15.0;       // Max Drawdown (%)
input int              InpMaxTradesPerDay = 2;          // Max Trades Per Day

input group "Trend Filter"
input int              InpRegimeMA        = 200;        // SMA Period
input int              InpMomentumDays    = 50;         // Momentum Period

input group "Entry"
input int              InpDonchian        = 20;         // Breakout Period
input int              InpATRPeriod       = 14;         // ATR Period
input double           InpMinATRPoints    = 0;          // Min ATR (Points)

input group "Exit"
input double           InpSLATR           = 2.5;        // Stop Loss (ATR)
input double           InpTrailATR        = 4.0;        // Trailing Stop (ATR)
input double           InpBreakevenR      = 1.0;        // Breakeven (R)
input double           InpTPR             = 0.0;        // Take Profit (R)
input bool             InpExitOnRegimeFlip= true;       // Exit On Trend Reversal
input int              InpMaxHoldBars     = 600;        // Max Hold (Bars)

input group "Filters"
input int              InpMaxSpreadPts    = 60;         // Max Spread (Points)
input int              InpStartHour       = 1;          // Start Hour
input int              InpEndHour         = 22;         // End Hour
input bool             InpFridayFilter    = true;       // Friday Filter
input int              InpFridayCutHour   = 19;         // Friday Close Hour
input int              InpSlippagePts     = 30;         // Max Slippage (Points)

input group "News Filter"
input bool             InpNewsFilter      = true;       // News Filter
input int              InpNewsBefore      = 30;         // Minutes Before
input int              InpNewsAfter       = 30;         // Minutes After
input string           InpNewsCurrency    = "USD";      // News Currency

input group "Dashboard"
input bool             InpShowPanel       = true;       // Show Dashboard
input int              InpPanelX          = 12;         // Position X
input int              InpPanelY          = 28;         // Position Y

input group "Research Lab"
input bool             InpLabLog          = false;      // Log Trades (CSV, Common\Files)
input string           InpLabTag          = "base";     // Log Tag
input double           InpLabADXMin       = 0;          // Min ADX H1 (0=off)
input double           InpLabADXD1Min     = 0;          // Min ADX D1 (0=off)
input double           InpLabMaxExt       = 0;          // Max Extension from EMA50 (ATR, 0=off)
input double           InpLabMinWidth     = 0;          // Min Channel Width (ATR, 0=off)
input double           InpLabMaxWidth     = 0;          // Max Channel Width (ATR, 0=off)
input double           InpLabMaxOver      = 0;          // Max Breakout Overshoot (ATR, 0=off)
input double           InpLabMaxBarRange  = 0;          // Max Breakout Bar Range (ATR, 0=off)
input double           InpLabMinClosePos  = 0;          // Min Close Location 0-1 (0=off)
input bool             InpLabH4Align      = false;      // Require H4 EMA50 Alignment
input double           InpLabMinATRRatio  = 0;          // Min ATR / 100-bar Avg (0=off)
input double           InpLabMaxATRRatio  = 0;          // Max ATR / 100-bar Avg (0=off)
input string           InpLabSkipHours    = "";         // Skip Entry Hours (e.g. 1,2,3)
input string           InpLabSkipDays     = "";         // Skip Entry Days (0=Sun..6=Sat)
input int              InpLabD1EMA        = 0;          // D1 Fast Trend: close & slope of EMA(n) agree (0=off)
input bool             InpLabDIDir        = false;      // D1 +DI/-DI Must Agree With Direction
input int              InpLabH1EMA        = 0;          // H1 Trend: close & slope of EMA(n) agree (0=off)
input bool             InpLabTickBE       = false;      // Breakeven Checked Every Tick
input double           InpLabPartialR     = 0;          // Partial Close Trigger (R, 0=off)
input double           InpLabPartialFrac  = 0.5;        // Partial Close Fraction
input bool             InpLabPartialBE    = true;       // Breakeven After Partial
input int              InpLabTimeStopBars = 0;          // Time Stop Bars (0=off)
input double           InpLabTimeStopMinR = 0.5;        // Time Stop Min Progress (R)
input double           InpLabLockGap      = 0;          // Profit Lock: after BE, SL follows best price at gap (R, 0=off)
input int              InpLabPBBars       = 0;          // Pullback Entry: wait N bars for retest of broken level (0=market)
input double           InpLabPBDepth      = 0.0;        // Pullback Depth beyond level (ATR, + = deeper)

input group "Mean-Reversion Sleeve (research)"
input bool             InpMR              = false;      // Enable MR Sleeve (magic + 1)
input ENUM_TIMEFRAMES  InpMRTF            = PERIOD_H4;  // MR Timeframe
input int              InpMREntry         = 0;          // MR Entry (0=RSI(2), 1=Bollinger close outside)
input double           InpMRRsiLo         = 10;         // RSI(2) Buy Below
input double           InpMRRsiHi         = 90;         // RSI(2) Sell Above
input double           InpMRBBDev         = 2.0;        // Bollinger Deviation
input int              InpMRExitMA        = 5;          // Exit When Close Crosses SMA(n)
input int              InpMRMaxBars       = 5;          // MR Max Hold Bars
input double           InpMRStopATR       = 2.5;        // MR Stop (ATR of MR TF)
input double           InpMRADXMax        = 20;         // Trade Only When Daily ADX Below (0=always)
input int              InpMRTrendMode     = 0;          // 0=Both Directions, 1=Only D1 SMA200 Side
input double           InpMRRisk          = 0.5;        // MR Risk Per Trade (%)

input group "Daily Trend Position Sleeve (research)"
input bool             InpDT              = false;      // Enable D1 Trend Sleeve (magic + 2)
input double           InpDTRisk          = 1.0;        // D1 Risk Per Position (%)
input double           InpDTStopATR       = 3.0;        // D1 Stop / Trail (ATR(20) D1)
input bool             InpDTLongOnly      = true;       // D1 Long Only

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

//--- dashboard state
const string   DP = "GTG_D_";
bool           g_dashOn        = false;
bool           g_dashCollapsed = false;
uint           g_dashLastMs    = 0;
double         g_dashAtr       = 0.0;
int            g_dashRegime    = 0;
long           g_chartFg       = 0;

//--- news filter state (high-impact events from the MT5 economic calendar)
datetime       g_newsTimes[];
string         g_newsNames[];
datetime       g_newsLoaded    = 0;
bool           g_newsOk        = false;

//+------------------------------------------------------------------+
//| RESEARCH LAB: per-trade feature logging + switchable experiments  |
//| (all experiments are off by default -> identical to GoldTrendGuard)|
//+------------------------------------------------------------------+
#define LAB_NONE     0
#define LAB_REGIME   1
#define LAB_MAXHOLD  2
#define LAB_TIMESTOP 3
#define LAB_GUARD    4

struct LabFeat
  {
   double atr, atrRatio, adxH1, adxD1, ext, width, over, barRange, closePos, d1Dist, mom50;
   int    h4Align, hour, dow, spread, d1Fast, diAlign, h1Align;
  };
int g_hD1EMA = INVALID_HANDLE, g_hH1EMA = INVALID_HANDLE;

// 1 when close is on the trade side of EMA(handle) and the EMA slopes the same way
int LabEmaAgree(int h, ENUM_TIMEFRAMES tf, double dir)
  {
   if(h == INVALID_HANDLE) return 1;
   double e1 = LabBuf(h, 0, 1), e2 = LabBuf(h, 0, 2), c = iClose(_Symbol, tf, 1);
   if(e1 <= 0.0 || e2 <= 0.0) return 0;
   return (dir * (c - e1) > 0.0 && dir * (e1 - e2) > 0.0) ? 1 : 0;
  }

struct LabRec
  {
   ulong    pid;
   bool     isLong;
   datetime tEntry;
   double   entry, sl0, risk, lots, riskMoney;
   LabFeat  f;
   double   maxFav, maxAdv, profit;
   bool     partialDone, beDone;
   int      partials, tag, sleeve;
  };

LabRec         g_lab[];
int            g_hADX    = INVALID_HANDLE;
int            g_hADXD1  = INVALID_HANDLE;
int            g_hEMA    = INVALID_HANDLE;
int            g_hEMAH4  = INVALID_HANDLE;
int            g_labFile = INVALID_HANDLE;

double LabBuf(int h, int buf, int shift)
  {
   if(h == INVALID_HANDLE) return 0.0;
   double b[];
   if(CopyBuffer(h, buf, shift, 1, b) != 1) return 0.0;
   return b[0];
  }

void LabInit()
  {
   g_hADX   = iADX(_Symbol, InpSignalTF, 14);
   g_hADXD1 = iADX(_Symbol, PERIOD_D1, 14);
   g_hEMA   = iMA(_Symbol, InpSignalTF, 50, 0, MODE_EMA, PRICE_CLOSE);
   g_hEMAH4 = iMA(_Symbol, PERIOD_H4, 50, 0, MODE_EMA, PRICE_CLOSE);
   if(InpLabD1EMA > 0) g_hD1EMA = iMA(_Symbol, PERIOD_D1, InpLabD1EMA, 0, MODE_EMA, PRICE_CLOSE);
   if(InpLabH1EMA > 0) g_hH1EMA = iMA(_Symbol, InpSignalTF, InpLabH1EMA, 0, MODE_EMA, PRICE_CLOSE);
   ArrayResize(g_lab, 0);
   if(!InpLabLog || MQLInfoInteger(MQL_OPTIMIZATION)) return;
   string fn = "GTG_trades_" + InpLabTag + ".csv";
   FileDelete(fn, FILE_COMMON);
   g_labFile = FileOpen(fn, FILE_WRITE | FILE_CSV | FILE_ANSI | FILE_COMMON, ',');
   if(g_labFile == INVALID_HANDLE) { PrintFormat("Lab log: cannot open %s (err %d)", fn, GetLastError()); return; }
   FileWrite(g_labFile, "pid", "dir", "entry_time", "hour", "dow", "entry", "sl0", "risk", "lots", "risk_money",
             "atr", "atr_ratio", "adx_h1", "adx_d1", "ext_ema50", "width", "overshoot", "bar_range", "close_pos",
             "h4_align", "d1_dist_pct", "mom50_pct", "spread", "exit_time", "bars_held", "profit", "r_mult",
             "mfe_r", "mae_r", "exit_reason", "partials");
   FileFlush(g_labFile);
  }

void LabDeinit()
  {
   if(g_hADX   != INVALID_HANDLE) IndicatorRelease(g_hADX);
   if(g_hADXD1 != INVALID_HANDLE) IndicatorRelease(g_hADXD1);
   if(g_hEMA   != INVALID_HANDLE) IndicatorRelease(g_hEMA);
   if(g_hEMAH4 != INVALID_HANDLE) IndicatorRelease(g_hEMAH4);
   if(g_labFile != INVALID_HANDLE) { FileClose(g_labFile); g_labFile = INVALID_HANDLE; }
  }

// features of the breakout, all measured on the closed signal bar (index 1)
void LabCompute(LabFeat &f, bool isLong, double c1, double hh1, double ll1, double atr)
  {
   double dir = isLong ? 1.0 : -1.0;
   double h1 = iHigh(_Symbol, InpSignalTF, 1), l1 = iLow(_Symbol, InpSignalTF, 1);
   f.atr = atr;
   f.atrRatio = 1.0;
   double a[];
   if(CopyBuffer(g_hATR, 0, 1, 100, a) == 100)
     {
      double s = 0.0;
      for(int i = 0; i < 100; i++) s += a[i];
      if(s > 0.0) f.atrRatio = atr / (s / 100.0);
     }
   f.adxH1 = LabBuf(g_hADX, 0, 1);
   f.adxD1 = LabBuf(g_hADXD1, 0, 1);
   double ema = LabBuf(g_hEMA, 0, 1);
   f.ext      = (ema > 0.0 && atr > 0.0) ? dir * (c1 - ema) / atr : 0.0;
   f.width    = (atr > 0.0) ? (hh1 - ll1) / atr : 0.0;
   f.over     = (atr > 0.0) ? (isLong ? (c1 - hh1) : (ll1 - c1)) / atr : 0.0;
   f.barRange = (atr > 0.0) ? (h1 - l1) / atr : 0.0;
   f.closePos = (h1 > l1) ? (isLong ? (c1 - l1) : (h1 - c1)) / (h1 - l1) : 0.5;
   double emaH4 = LabBuf(g_hEMAH4, 0, 1), cH4 = iClose(_Symbol, PERIOD_H4, 1);
   f.h4Align  = (emaH4 > 0.0 && dir * (cH4 - emaH4) > 0.0) ? 1 : 0;
   double d1c = iClose(_Symbol, PERIOD_D1, 1), sma = LabBuf(g_hMA, 0, 1);
   f.d1Dist   = (sma > 0.0) ? dir * (d1c - sma) / sma * 100.0 : 0.0;
   double d1n = iClose(_Symbol, PERIOD_D1, 51);
   f.mom50    = (d1n > 0.0) ? dir * (d1c / d1n - 1.0) * 100.0 : 0.0;
   f.d1Fast  = LabEmaAgree(g_hD1EMA, PERIOD_D1, dir);
   f.h1Align = LabEmaAgree(g_hH1EMA, InpSignalTF, dir);
   double pdi = LabBuf(g_hADXD1, 1, 1), mdi = LabBuf(g_hADXD1, 2, 1);
   f.diAlign = (dir * (pdi - mdi) > 0.0) ? 1 : 0;
   MqlDateTime t; TimeToStruct(TimeCurrent(), t);
   f.hour   = t.hour;
   f.dow    = t.day_of_week;
   f.spread = (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
  }

bool LabListed(int v, string list)
  {
   if(StringLen(list) == 0) return false;
   string parts[];
   int n = StringSplit(list, ',', parts);
   for(int i = 0; i < n; i++)
     {
      string p = parts[i];
      StringTrimLeft(p); StringTrimRight(p);
      if(StringLen(p) > 0 && (int)StringToInteger(p) == v) return true;
     }
   return false;
  }

bool LabPass(const LabFeat &f)
  {
   if(InpLabADXMin      > 0.0 && f.adxH1    < InpLabADXMin)      return false;
   if(InpLabADXD1Min    > 0.0 && f.adxD1    < InpLabADXD1Min)    return false;
   if(InpLabMaxExt      > 0.0 && f.ext      > InpLabMaxExt)      return false;
   if(InpLabMinWidth    > 0.0 && f.width    < InpLabMinWidth)    return false;
   if(InpLabMaxWidth    > 0.0 && f.width    > InpLabMaxWidth)    return false;
   if(InpLabMaxOver     > 0.0 && f.over     > InpLabMaxOver)     return false;
   if(InpLabMaxBarRange > 0.0 && f.barRange > InpLabMaxBarRange) return false;
   if(InpLabMinClosePos > 0.0 && f.closePos < InpLabMinClosePos) return false;
   if(InpLabH4Align && f.h4Align == 0)                           return false;
   if(InpLabMinATRRatio > 0.0 && f.atrRatio < InpLabMinATRRatio) return false;
   if(InpLabMaxATRRatio > 0.0 && f.atrRatio > InpLabMaxATRRatio) return false;
   if(InpLabD1EMA > 0 && f.d1Fast == 0)  return false;
   if(InpLabH1EMA > 0 && f.h1Align == 0) return false;
   if(InpLabDIDir && f.diAlign == 0)     return false;
   if(LabListed(f.hour, InpLabSkipHours)) return false;
   if(LabListed(f.dow,  InpLabSkipDays))  return false;
   return true;
  }

int LabFind(ulong pid)
  {
   for(int k = ArraySize(g_lab) - 1; k >= 0; k--)
      if(g_lab[k].pid == pid) return k;
   return -1;
  }

void LabSetTag(ulong pid, int tag)
  {
   int k = LabFind(pid);
   if(k >= 0) g_lab[k].tag = tag;
  }

bool LabSelectPos(ulong pid)
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
      if(PositionGetTicket(i) > 0 && (ulong)PositionGetInteger(POSITION_IDENTIFIER) == pid) return true;
   return false;
  }

void LabOnEntry(ulong pid, bool isLong, const LabFeat &f, double fill, double sl, double lots)
  {
   int k = ArraySize(g_lab);
   ArrayResize(g_lab, k + 1);
   g_lab[k].pid    = pid;
   g_lab[k].isLong = isLong;
   g_lab[k].tEntry = TimeCurrent();
   g_lab[k].entry  = fill;
   g_lab[k].sl0    = sl;
   g_lab[k].risk   = MathAbs(fill - sl);
   g_lab[k].lots   = lots;
   double pl = 0.0;
   if(!OrderCalcProfit(isLong ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, _Symbol, lots, fill, sl, pl)) pl = 0.0;
   g_lab[k].riskMoney   = MathAbs(pl);
   g_lab[k].f           = f;
   g_lab[k].maxFav      = 0.0;
   g_lab[k].maxAdv      = 0.0;
   g_lab[k].profit      = 0.0;
   g_lab[k].partialDone = false;
   g_lab[k].beDone      = false;
   g_lab[k].sleeve      = 0;
   g_lab[k].partials    = 0;
   g_lab[k].tag         = LAB_NONE;
  }

// move the stop of lab record k to breakeven (+ current spread) if that tightens it
void LabMoveToBE(int k, double bid, double ask)
  {
   if(!LabSelectPos(g_lab[k].pid)) return;
   ulong  ticket = (ulong)PositionGetInteger(POSITION_TICKET);
   double open = PositionGetDouble(POSITION_PRICE_OPEN), cur = PositionGetDouble(POSITION_SL), tp = PositionGetDouble(POSITION_TP);
   double be   = NormPrice(g_lab[k].isLong ? open + (ask - bid) : open - (ask - bid));
   bool better = g_lab[k].isLong ? (be > cur + _Point) : (cur == 0.0 || be < cur - _Point);
   bool roomOk = g_lab[k].isLong ? (bid - be >= StopsMinDistance()) : (be - ask >= StopsMinDistance());
   if(better && roomOk) g_trade.PositionModify(ticket, be, tp);
  }

// pending pullback entry state
int      g_pbDir = 0;
double   g_pbLevel = 0.0, g_pbRisk = 0.0;
datetime g_pbExpire = 0;
LabFeat  g_pbFeat;

// every tick: fill a pending pullback entry when price retests the broken level
void LabPullbackTick()
  {
   if(g_pbDir == 0) return;
   if(TimeCurrent() >= g_pbExpire || CountPositions() > 0 || Regime() != g_pbDir) { g_pbDir = 0; return; }
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK), bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   bool touch = (g_pbDir > 0) ? ask <= g_pbLevel : bid >= g_pbLevel;
   if(!touch || !CanTradeNow() || g_tradesToday >= InpMaxTradesPerDay) return;
   bool   isLong = g_pbDir > 0;
   double price  = isLong ? ask : bid;
   double dist   = MathMax(g_pbRisk, StopsMinDistance());
   double sl     = NormPrice(isLong ? price - dist : price + dist);
   double lots   = LotsForRisk(isLong ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, price, sl);
   g_pbDir = 0;
   if(lots <= 0.0) return;
   bool ok = isLong ? g_trade.Buy(lots, _Symbol, 0.0, sl, 0.0, InpComment) : g_trade.Sell(lots, _Symbol, 0.0, sl, 0.0, InpComment);
   if(!ok) return;
   g_tradesToday++;
   ulong posId = 0, deal = g_trade.ResultDeal();
   if(deal > 0 && HistoryDealSelect(deal)) posId = (ulong)HistoryDealGetInteger(deal, DEAL_POSITION_ID);
   if(posId == 0) return;
   GlobalVariableSet(RiskKey(posId), dist);
   LabOnEntry(posId, isLong, g_pbFeat, g_trade.ResultPrice(), sl, lots);
  }

// every tick: track excursions, run the tick-breakeven and partial take-profit experiments
void LabTick()
  {
   int n = ArraySize(g_lab);
   if(n == 0) return;
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   for(int k = n - 1; k >= 0; k--)
     {
      double px  = g_lab[k].isLong ? bid : ask;
      double fav = g_lab[k].isLong ? px - g_lab[k].entry : g_lab[k].entry - px;
      if(fav  > g_lab[k].maxFav) g_lab[k].maxFav = fav;
      if(-fav > g_lab[k].maxAdv) g_lab[k].maxAdv = -fav;
      if(g_lab[k].sleeve != 0) continue;   // trend-sleeve experiments only

      if(InpLabTickBE && InpBreakevenR > 0.0 && !g_lab[k].beDone && g_lab[k].risk > 0.0
         && fav >= InpBreakevenR * g_lab[k].risk)
        {
         g_lab[k].beDone = true;
         LabMoveToBE(k, bid, ask);
        }

      //--- profit lock: once past breakeven, the stop follows the best price at a fixed R gap
      if(InpLabLockGap > 0.0 && g_lab[k].beDone && g_lab[k].risk > 0.0 && LabSelectPos(g_lab[k].pid))
        {
         double lockR = g_lab[k].maxFav / g_lab[k].risk - InpLabLockGap;
         if(lockR > 0.0)
           {
            ulong  tk  = (ulong)PositionGetInteger(POSITION_TICKET);
            double cur = PositionGetDouble(POSITION_SL);
            double nsl = NormPrice(g_lab[k].isLong ? g_lab[k].entry + lockR * g_lab[k].risk : g_lab[k].entry - lockR * g_lab[k].risk);
            double step = 0.05 * g_lab[k].risk;
            bool better = g_lab[k].isLong ? nsl > cur + step : (cur == 0.0 || nsl < cur - step);
            bool room   = g_lab[k].isLong ? bid - nsl >= StopsMinDistance() : nsl - ask >= StopsMinDistance();
            if(better && room) g_trade.PositionModify(tk, nsl, PositionGetDouble(POSITION_TP));
           }
        }

      if(InpLabPartialR <= 0.0 || g_lab[k].partialDone || g_lab[k].risk <= 0.0) continue;
      if(fav < InpLabPartialR * g_lab[k].risk) continue;
      g_lab[k].partialDone = true;
      if(!LabSelectPos(g_lab[k].pid)) continue;
      ulong  ticket = (ulong)PositionGetInteger(POSITION_TICKET);
      double vol    = PositionGetDouble(POSITION_VOLUME);
      double step   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
      double vmin   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
      if(step <= 0.0) step = 0.01;
      double part = MathFloor(vol * InpLabPartialFrac / step + 1e-8) * step;
      if(part >= vmin - 1e-10 && vol - part >= vmin - 1e-10)
        {
         int digits = (int)MathMax(0, MathRound(-MathLog10(step)));
         if(!g_trade.PositionClosePartial(ticket, NormalizeDouble(part, digits)))
            PrintFormat("Lab partial close failed #%I64u: %u", ticket, g_trade.ResultRetcode());
        }
      if(InpLabPartialBE)
        {
         g_lab[k].beDone = true;
         LabMoveToBE(k, bid, ask);
        }
     }
  }

//+------------------------------------------------------------------+
//| MEAN-REVERSION SLEEVE (research): trades only in weak daily trends|
//+------------------------------------------------------------------+
CTrade   g_mrTrade;
datetime g_mrLastBar = 0;
int      g_hMRRsi = INVALID_HANDLE, g_hMRBB = INVALID_HANDLE, g_hMRMA = INVALID_HANDLE, g_hMRATR = INVALID_HANDLE;

void MRInit()
  {
   if(!InpMR) return;
   g_hMRRsi = iRSI(_Symbol, InpMRTF, 2, PRICE_CLOSE);
   g_hMRBB  = iBands(_Symbol, InpMRTF, 20, 0, InpMRBBDev, PRICE_CLOSE);
   g_hMRMA  = iMA(_Symbol, InpMRTF, InpMRExitMA, 0, MODE_SMA, PRICE_CLOSE);
   g_hMRATR = iATR(_Symbol, InpMRTF, 14);
   g_mrTrade.SetExpertMagicNumber(InpMagic + 1);
   g_mrTrade.SetDeviationInPoints(InpSlippagePts);
   g_mrTrade.SetTypeFillingBySymbol(_Symbol);
   g_mrTrade.LogLevel(LOG_LEVEL_ERRORS);
  }

void MRProcess()
  {
   if(!InpMR) return;
   datetime b = iTime(_Symbol, InpMRTF, 0);
   if(b == 0 || b == g_mrLastBar) return;
   g_mrLastBar = b;
   ulong  mg = InpMagic + 1;
   double c1 = iClose(_Symbol, InpMRTF, 1);
   double ma = LabBuf(g_hMRMA, 0, 1);

   //--- manage open MR position: exit on mean touch or time
   int open = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0 || PositionGetString(POSITION_SYMBOL) != _Symbol || (ulong)PositionGetInteger(POSITION_MAGIC) != mg) continue;
      open++;
      bool isLong = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
      int  held   = iBarShift(_Symbol, InpMRTF, (datetime)PositionGetInteger(POSITION_TIME), false);
      bool exitNow = (InpMRMaxBars > 0 && held >= InpMRMaxBars) || (ma > 0.0 && (isLong ? c1 > ma : c1 < ma));
      if(exitNow && g_mrTrade.PositionClose(tk)) open--;
     }
   if(open > 0) return;

   //--- regime gate: only when the daily trend is weak (trend sleeve is idle)
   double adx = LabBuf(g_hADXD1, 0, 1);
   if(InpMRADXMax > 0.0 && (adx <= 0.0 || adx > InpMRADXMax)) return;
   if(!EntryWindowOpen() || !CanTradeNow()) return;

   bool longSig = false, shortSig = false;
   if(InpMREntry == 0)
     {
      double rsi = LabBuf(g_hMRRsi, 0, 1);
      if(rsi <= 0.0) return;
      longSig = rsi < InpMRRsiLo; shortSig = rsi > InpMRRsiHi;
     }
   else
     {
      double up = LabBuf(g_hMRBB, 1, 1), lo = LabBuf(g_hMRBB, 2, 1);
      if(up <= 0.0 || lo <= 0.0) return;
      longSig = c1 < lo; shortSig = c1 > up;
     }
   if(InpMRTrendMode == 1)
     {
      double sma = LabBuf(g_hMA, 0, 1), d1c = iClose(_Symbol, PERIOD_D1, 1);
      if(sma <= 0.0) return;
      if(d1c < sma) longSig = false;
      if(d1c > sma) shortSig = false;
     }
   if(!longSig && !shortSig) return;

   double atr = LabBuf(g_hMRATR, 0, 1);
   if(atr <= 0.0) return;
   double price = longSig ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double dist  = MathMax(atr * InpMRStopATR, StopsMinDistance());
   double sl    = NormPrice(longSig ? price - dist : price + dist);
   double lots  = LotsForRisk(longSig ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, price, sl);
   double step  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(step <= 0.0) step = 0.01;
   lots = MathFloor(lots * InpMRRisk / InpRiskPct / step + 1e-8) * step;
   if(lots < SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN) - 1e-10) return;
   int digits = (int)MathMax(0, MathRound(-MathLog10(step)));
   lots = NormalizeDouble(lots, digits);
   bool ok = longSig ? g_mrTrade.Buy(lots, _Symbol, 0.0, sl, 0.0, "GTG_MR") : g_mrTrade.Sell(lots, _Symbol, 0.0, sl, 0.0, "GTG_MR");
   if(!ok || (g_mrTrade.ResultRetcode() != TRADE_RETCODE_DONE && g_mrTrade.ResultRetcode() != TRADE_RETCODE_DONE_PARTIAL)) return;
   ulong pid = 0, deal = g_mrTrade.ResultDeal();
   if(deal > 0 && HistoryDealSelect(deal)) pid = (ulong)HistoryDealGetInteger(deal, DEAL_POSITION_ID);
   if(pid == 0) return;
   LabFeat f; ZeroMemory(f);
   LabOnEntry(pid, longSig, f, g_mrTrade.ResultPrice(), sl, lots);
   g_lab[ArraySize(g_lab) - 1].sleeve = 1;
  }

//+------------------------------------------------------------------+
//| DAILY TREND POSITION SLEEVE (research): ride multi-month trends   |
//| entry when D1 regime turns on, chandelier trail on daily closes,  |
//| exit on regime flip.                                              |
//+------------------------------------------------------------------+
CTrade   g_dtTrade;
datetime g_dtLastBar = 0;
int      g_hDTATR = INVALID_HANDLE;

void DTInit()
  {
   if(!InpDT) return;
   g_hDTATR = iATR(_Symbol, PERIOD_D1, 20);
   g_dtTrade.SetExpertMagicNumber(InpMagic + 2);
   g_dtTrade.SetDeviationInPoints(InpSlippagePts);
   g_dtTrade.SetTypeFillingBySymbol(_Symbol);
   g_dtTrade.LogLevel(LOG_LEVEL_ERRORS);
  }

void DTProcess()
  {
   if(!InpDT) return;
   datetime b = iTime(_Symbol, PERIOD_D1, 0);
   if(b == 0 || b == g_dtLastBar) return;
   g_dtLastBar = b;
   ulong  mg  = InpMagic + 2;
   int    reg = Regime();
   double atr = LabBuf(g_hDTATR, 0, 1);
   if(atr <= 0.0) return;
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);

   int open = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0 || PositionGetString(POSITION_SYMBOL) != _Symbol || (ulong)PositionGetInteger(POSITION_MAGIC) != mg) continue;
      bool isLong = PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY;
      if((isLong && reg < 0) || (!isLong && reg > 0)) { g_dtTrade.PositionClose(tk); continue; }
      open++;
      int held = iBarShift(_Symbol, PERIOD_D1, (datetime)PositionGetInteger(POSITION_TIME), false);
      if(held < 1) continue;
      double cur = PositionGetDouble(POSITION_SL), nsl = cur;
      if(isLong)  { int ih = iHighest(_Symbol, PERIOD_D1, MODE_CLOSE, held, 1); if(ih >= 0) nsl = MathMax(cur, iClose(_Symbol, PERIOD_D1, ih) - atr * InpDTStopATR); }
      else        { int il = iLowest (_Symbol, PERIOD_D1, MODE_CLOSE, held, 1); if(il >= 0) nsl = (cur == 0.0) ? iClose(_Symbol, PERIOD_D1, il) + atr * InpDTStopATR : MathMin(cur, iClose(_Symbol, PERIOD_D1, il) + atr * InpDTStopATR); }
      nsl = NormPrice(nsl);
      bool better = isLong ? nsl > cur + _Point : (cur == 0.0 || nsl < cur - _Point);
      bool room   = isLong ? bid - nsl >= StopsMinDistance() : nsl - ask >= StopsMinDistance();
      if(better && room) g_dtTrade.PositionModify(tk, nsl, 0.0);
     }
   if(open > 0 || reg == 0 || (InpDTLongOnly && reg < 0) || !CanTradeNow()) return;

   bool   isLong = reg > 0;
   double price  = isLong ? ask : bid;
   double sl     = NormPrice(isLong ? price - atr * InpDTStopATR : price + atr * InpDTStopATR);
   double lots   = LotsForRisk(isLong ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, price, sl);
   double step   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(step <= 0.0) step = 0.01;
   lots = MathFloor(lots * InpDTRisk / InpRiskPct / step + 1e-8) * step;
   if(lots < SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN) - 1e-10) return;
   lots = NormalizeDouble(lots, (int)MathMax(0, MathRound(-MathLog10(step))));
   bool ok = isLong ? g_dtTrade.Buy(lots, _Symbol, 0.0, sl, 0.0, "GTG_D1") : g_dtTrade.Sell(lots, _Symbol, 0.0, sl, 0.0, "GTG_D1");
   if(!ok) return;
   ulong pid = 0, deal = g_dtTrade.ResultDeal();
   if(deal > 0 && HistoryDealSelect(deal)) pid = (ulong)HistoryDealGetInteger(deal, DEAL_POSITION_ID);
   if(pid == 0) return;
   LabFeat f; ZeroMemory(f);
   LabOnEntry(pid, isLong, f, g_dtTrade.ResultPrice(), sl, lots);
   g_lab[ArraySize(g_lab) - 1].sleeve = 2;
  }

// write one CSV row per position when it is fully closed
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
  {
   if(trans.type != TRADE_TRANSACTION_DEAL_ADD) return;
   if(!HistoryDealSelect(trans.deal)) return;
   if(HistoryDealGetString(trans.deal, DEAL_SYMBOL) != _Symbol) return;
   ulong dm = (ulong)HistoryDealGetInteger(trans.deal, DEAL_MAGIC);
   if(dm != InpMagic && dm != InpMagic + 1 && dm != InpMagic + 2) return;
   long de = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
   if(de != DEAL_ENTRY_OUT && de != DEAL_ENTRY_OUT_BY) return;
   ulong pid = (ulong)HistoryDealGetInteger(trans.deal, DEAL_POSITION_ID);
   int k = LabFind(pid);
   if(k < 0) return;
   g_lab[k].profit += HistoryDealGetDouble(trans.deal, DEAL_PROFIT) + HistoryDealGetDouble(trans.deal, DEAL_SWAP)
                    + HistoryDealGetDouble(trans.deal, DEAL_COMMISSION);
   if(LabSelectPos(pid)) { g_lab[k].partials++; return; }   // partial close, position still open

   long reason = HistoryDealGetInteger(trans.deal, DEAL_REASON);
   string why = "other";
   if(reason == DEAL_REASON_SL)      why = (g_lab[k].profit > 0.0) ? "sl_profit" : "sl_loss";
   else if(reason == DEAL_REASON_TP) why = "tp";
   else if(reason == DEAL_REASON_SO) why = "stopout";
   else if(reason == DEAL_REASON_EXPERT)
     {
      if(g_lab[k].tag == LAB_REGIME)        why = "regime";
      else if(g_lab[k].tag == LAB_MAXHOLD)  why = "maxhold";
      else if(g_lab[k].tag == LAB_TIMESTOP) why = "timestop";
      else if(g_lab[k].tag == LAB_GUARD)    why = "guard";
      else                                  why = "expert";
     }
   if(g_labFile != INVALID_HANDLE)
     {
      datetime tx   = (datetime)HistoryDealGetInteger(trans.deal, DEAL_TIME);
      int      bars = iBarShift(_Symbol, InpSignalTF, g_lab[k].tEntry, false);
      double   rr   = g_lab[k].risk;
      double   rm   = (g_lab[k].riskMoney > 0.0) ? g_lab[k].profit / g_lab[k].riskMoney : 0.0;
      FileWrite(g_labFile, (long)pid, (g_lab[k].sleeve == 1 ? "mr" : (g_lab[k].sleeve == 2 ? "dt" : "")) + (g_lab[k].isLong ? "long" : "short"),
                TimeToString(g_lab[k].tEntry, TIME_DATE | TIME_MINUTES), g_lab[k].f.hour, g_lab[k].f.dow,
                DoubleToString(g_lab[k].entry, _Digits), DoubleToString(g_lab[k].sl0, _Digits),
                DoubleToString(rr, 3), DoubleToString(g_lab[k].lots, 2), DoubleToString(g_lab[k].riskMoney, 2),
                DoubleToString(g_lab[k].f.atr, 3), DoubleToString(g_lab[k].f.atrRatio, 3),
                DoubleToString(g_lab[k].f.adxH1, 2), DoubleToString(g_lab[k].f.adxD1, 2),
                DoubleToString(g_lab[k].f.ext, 3), DoubleToString(g_lab[k].f.width, 3),
                DoubleToString(g_lab[k].f.over, 3), DoubleToString(g_lab[k].f.barRange, 3),
                DoubleToString(g_lab[k].f.closePos, 3), g_lab[k].f.h4Align,
                DoubleToString(g_lab[k].f.d1Dist, 3), DoubleToString(g_lab[k].f.mom50, 3), g_lab[k].f.spread,
                TimeToString(tx, TIME_DATE | TIME_MINUTES), bars, DoubleToString(g_lab[k].profit, 2),
                DoubleToString(rm, 3), DoubleToString(rr > 0.0 ? g_lab[k].maxFav / rr : 0.0, 3),
                DoubleToString(rr > 0.0 ? g_lab[k].maxAdv / rr : 0.0, 3), why, g_lab[k].partials);
      FileFlush(g_labFile);
     }
   ArrayRemove(g_lab, k, 1);
  }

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

   TesterHideIndicators(true);   // keep the visual tester chart clean for the dashboard
   g_hATR = iATR(_Symbol, InpSignalTF, InpATRPeriod);
   if(g_hATR == INVALID_HANDLE) { Print("iATR failed: ", GetLastError()); return INIT_FAILED; }
   if(InpRegimeMA > 0)
     {
      g_hMA = iMA(_Symbol, PERIOD_D1, InpRegimeMA, 0, MODE_SMA, PRICE_CLOSE);
      if(g_hMA == INVALID_HANDLE) { Print("iMA failed: ", GetLastError()); return INIT_FAILED; }
     }

   LabInit();
   MRInit();
   DTInit();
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

   g_dashOn = InpShowPanel && !MQLInfoInteger(MQL_OPTIMIZATION) &&
              !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));
   if(g_dashOn)
     {
      g_chartFg = ChartGetInteger(0, CHART_FOREGROUND);
      ChartSetInteger(0, CHART_FOREGROUND, false);   // keep candles behind the panel
      EventSetTimer(1);
      DashUpdate(true);
     }
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_hATR != INVALID_HANDLE) IndicatorRelease(g_hATR);
   if(g_hMA  != INVALID_HANDLE) IndicatorRelease(g_hMA);
   LabDeinit();
   EventKillTimer();
   if(g_dashOn) { DashDestroy(); ChartSetInteger(0, CHART_FOREGROUND, g_chartFg); }
   Comment("");
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   UpdateDay();
   bool guardsOk = RiskGuards();
   DashUpdate(false);
   if(!guardsOk) return;
   LabTick();
   LabPullbackTick();
   MRProcess();
   DTProcess();

   datetime bar = iTime(_Symbol, InpSignalTF, 0);
   if(bar == 0) return;
   if(bar == g_lastBar) return;   // everything below runs once per closed bar
   g_lastBar = bar;

   if(Bars(_Symbol, InpSignalTF) < InpDonchian + InpATRPeriod + 5) return;

   double atr = Atr(1);
   if(atr <= 0.0) return;
   int regime = Regime();          // +1 bull, -1 bear, 0 neutral/unknown
   g_dashAtr = atr; g_dashRegime = regime;

   ManagePositions(atr, regime);

   if(CountPositions() == 0)
      CheckEntry(atr, regime);

   DashUpdate(true);
  }

//+------------------------------------------------------------------+
void OnTimer() { DashUpdate(true); }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_CLICK && sparam == DP + "btn")
     {
      g_dashCollapsed = !g_dashCollapsed;
      DashDestroy();
      DashUpdate(true);
     }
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

   LabFeat lf;
   LabCompute(lf, longSig, c1, hh1, ll1, atr);
   if(!LabPass(lf)) return;

   //--- LAB: pullback entry - arm a pending retest instead of buying the breakout bar
   if(InpLabPBBars > 0)
     {
      g_pbDir     = longSig ? 1 : -1;
      g_pbLevel   = longSig ? hh1 - InpLabPBDepth * atr : ll1 + InpLabPBDepth * atr;
      g_pbRisk    = atr * InpSLATR;
      g_pbExpire  = iTime(_Symbol, InpSignalTF, 0) + InpLabPBBars * PeriodSeconds(InpSignalTF);
      g_pbFeat    = lf;
      return;
     }

   string newsName;
   if(NewsBlocked(newsName))
     {
      PrintFormat("%s signal skipped: inside news window (%s)", longSig ? "BUY" : "SELL", newsName);
      return;
     }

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
      LabOnEntry(posId, longSig, lf, g_trade.ResultPrice(), sl, lots);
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
         LabSetTag(g_pos.Identifier(), LAB_REGIME);
         if(g_trade.PositionClose(ticket)) { Print("Closed on D1 regime flip #", ticket); GlobalVariableDel(RiskKey(g_pos.Identifier())); }
         continue;
        }

      //--- time exit
      int barsHeld = iBarShift(_Symbol, InpSignalTF, g_pos.Time(), false);
      if(InpMaxHoldBars > 0 && barsHeld >= InpMaxHoldBars)
        {
         LabSetTag(g_pos.Identifier(), LAB_MAXHOLD);
         if(g_trade.PositionClose(ticket)) { Print("Closed on max hold time #", ticket); GlobalVariableDel(RiskKey(g_pos.Identifier())); }
         continue;
        }

      //--- LAB: time stop for trades that never got going
      if(InpLabTimeStopBars > 0 && barsHeld >= InpLabTimeStopBars)
        {
         int lk = LabFind(g_pos.Identifier());
         if(lk >= 0 && g_lab[lk].risk > 0.0 && g_lab[lk].maxFav < InpLabTimeStopMinR * g_lab[lk].risk)
           {
            g_lab[lk].tag = LAB_TIMESTOP;
            if(g_trade.PositionClose(ticket)) GlobalVariableDel(RiskKey(g_pos.Identifier()));
            continue;
           }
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
      LabSetTag(id, LAB_GUARD);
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
      if(g_newsOk || ArraySize(g_newsTimes) == 0)
         PrintFormat("News filter: calendar unavailable (error %d) - entries are NOT news-filtered", GetLastError());
      g_newsOk = false;
      return;
     }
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

// next upcoming high-impact event; false if none loaded
bool NewsNext(datetime &t, string &name)
  {
   t = 0; name = "";
   datetime now = TimeTradeServer();
   for(int i = 0; i < ArraySize(g_newsTimes); i++)
      if(g_newsTimes[i] > now && (t == 0 || g_newsTimes[i] < t))
        { t = g_newsTimes[i]; name = g_newsNames[i]; }
   return t > 0;
  }

string ShortText(string s, int maxLen)
  {
   return StringLen(s) <= maxLen ? s : StringSubstr(s, 0, maxLen - 2) + "..";
  }

string FmtCountdown(int secs)
  {
   if(secs < 0) secs = 0;
   int d = secs / 86400, h = (secs % 86400) / 3600, m = (secs % 3600) / 60;
   if(d > 0) return StringFormat("%dd %dh", d, h);
   if(h > 0) return StringFormat("%dh %02dm", h, m);
   return StringFormat("%dm", m);
  }

//+------------------------------------------------------------------+
//| On-chart dashboard (display only - never affects trading logic)  |
//+------------------------------------------------------------------+
#define D_W        300
#define D_PAD      14
#define D_ROW      19
#define D_H_FULL   520   // expanded panel height (header 54 + sections 114+95+125+106 + footer 26)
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

string FmtNum(double v, int digits = 2)
  {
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
   uint now = GetTickCount();
   if(!force && now - g_dashLastMs < 250) return;
   g_dashLastMs = now;

   int x = InpPanelX, y0 = InpPanelY;
   string tfName = StringSubstr(EnumToString(InpSignalTF), 7);

   //--- status
   bool halted = GlobalVariableCheck(g_gvHalt) && GlobalVariableGet(g_gvHalt) > 0.5;
   bool algoOff = !MQLInfoInteger(MQL_TESTER) &&
                  (!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) || !MQLInfoInteger(MQL_TRADE_ALLOWED));
   int  nPos = CountPositions();
   string newsNow;
   bool newsBlock = NewsBlocked(newsNow);
   string st; color sc;
   if(halted)               { st = "HALTED";   sc = C_RED;   }
   else if(g_dayBlocked)    { st = "PAUSED";   sc = C_AMBER; }
   else if(algoOff)         { st = "ALGO OFF"; sc = C_AMBER; }
   else if(nPos > 0)        { st = "IN TRADE"; sc = C_GOLD;  }
   else if(newsBlock)       { st = "NEWS";     sc = C_AMBER; }
   else if(!EntryWindowOpen()) { st = "STANDBY"; sc = C_MUTED; }
   else                     { st = "ACTIVE";   sc = C_GREEN; }

   //--- frame + header (created first so it is drawn underneath)
   DRect("bg", x, y0, D_W, g_dashCollapsed ? 44 : D_H_FULL, C_BG, C_LINE);
   DRect("hd", x, y0, D_W, 44, C_HEAD, C_LINE);
   DRect("acc", x, y0, 3, 44, C_GOLD, C_GOLD);
   DText("title", x + D_PAD, y0 + 6, "GoldTrendGuard", C_TEXT, 11, "Segoe UI Semibold");
   DText("sub", x + D_PAD, y0 + 25, StringFormat("v1.00  |  %s  |  %s", _Symbol, tfName), C_MUTED, 8);
   int pillW = 70, pillX = x + D_W - D_PAD - 24 - 6 - pillW;
   DRect("pill", pillX, y0 + 12, pillW, 20, sc, sc);
   DText("pillt", pillX + pillW / 2, y0 + 22, st, C'14,17,23', 8, "Segoe UI Semibold", ANCHOR_CENTER);
   DButton("btn", x + D_W - D_PAD - 24, y0 + 12, 24, 20, g_dashCollapsed ? "+" : "-");

   if(g_dashCollapsed) { ChartRedraw(0); return; }

   string cur  = AccountInfoString(ACCOUNT_CURRENCY);
   double bal  = AccountInfoDouble(ACCOUNT_BALANCE);
   double eq   = AccountInfoDouble(ACCOUNT_EQUITY);
   double peak = MathMax(GlobalVariableGet(g_gvPeak), eq);
   double dd   = peak > 0 ? (peak - eq) / peak * 100.0 : 0.0;
   int y = y0 + 54;

   //--- ACCOUNT
   y = DSection("s1", x, y, "ACCOUNT");
   DRow("bal", x, y, "Balance", FmtNum(bal) + " " + cur, C_TEXT);                    y += D_ROW;
   DRow("eq",  x, y, "Equity",  FmtNum(eq) + " " + cur, C_TEXT);                     y += D_ROW;
   DRow("fl",  x, y, "Floating P/L", FmtSigned(eq - bal) + " " + cur, PnlColor(eq - bal)); y += D_ROW;
   DRow("dd",  x, y, "Drawdown", StringFormat("%.2f%%  /  %.1f%%", dd, InpMaxDDPct), dd > 0.005 ? C_TEXT : C_MUTED); y += D_ROW;
   DBar("ddb", x, y, InpMaxDDPct > 0 ? dd / InpMaxDDPct : 0.0);                       y += 14;

   //--- TODAY
   y = DSection("s2", x, y, "TODAY");
   double dayPL  = g_dayStartEq > 0 ? eq - g_dayStartEq : 0.0;
   double dayPct = g_dayStartEq > 0 ? dayPL / g_dayStartEq * 100.0 : 0.0;
   DRow("dpl", x, y, "Day P/L", StringFormat("%s %s  (%s%%)", FmtSigned(dayPL), cur, FmtSigned(dayPct)), PnlColor(dayPL)); y += D_ROW;
   DRow("dtr", x, y, "Trades", StringFormat("%d / %d", g_tradesToday, InpMaxTradesPerDay),
        g_tradesToday >= InpMaxTradesPerDay ? C_AMBER : C_TEXT);                      y += D_ROW;
   double used = (InpDailyLossPct > 0 && dayPct < 0) ? -dayPct / InpDailyLossPct : 0.0;
   DRow("dll", x, y, "Daily Loss Limit", StringFormat("%.0f%% used  /  %.1f%%", MathMin(used, 1.0) * 100.0, InpDailyLossPct), C_TEXT); y += D_ROW;
   DBar("dlb", x, y, used);                                                            y += 14;

   //--- MARKET
   y = DSection("s3", x, y, "MARKET");
   string trend = g_dashRegime > 0 ? "BULLISH" : (g_dashRegime < 0 ? "BEARISH" : "NEUTRAL");
   color  tc    = g_dashRegime > 0 ? C_GREEN : (g_dashRegime < 0 ? C_RED : C_MUTED);
   long   spr   = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   DRow("tr",  x, y, "Trend (D1)", trend, tc);                                          y += D_ROW;
   DRow("atr", x, y, StringFormat("ATR (%d)", InpATRPeriod), g_dashAtr > 0 ? DoubleToString(g_dashAtr, _Digits) : "-", C_TEXT); y += D_ROW;
   DRow("spr", x, y, "Spread", StringFormat("%d pts", (int)spr),
        (InpMaxSpreadPts > 0 && spr > InpMaxSpreadPts) ? C_RED : C_TEXT);              y += D_ROW;
   bool open = EntryWindowOpen();
   DRow("ses", x, y, "Session", open ? "OPEN" : "CLOSED", open ? C_GREEN : C_MUTED);  y += D_ROW;
   string newsTxt; color newsC;
   datetime nt; string nn;
   if(!InpNewsFilter)                       { newsTxt = "OFF";            newsC = C_MUTED; }
   else if(MQLInfoInteger(MQL_TESTER))      { newsTxt = "N/A IN TESTER";  newsC = C_MUTED; }
   else if(!g_newsOk)                       { newsTxt = "NO DATA";        newsC = C_AMBER; }
   else if(newsBlock)                       { newsTxt = "BLOCKED  " + ShortText(newsNow, 16); newsC = C_AMBER; }
   else if(NewsNext(nt, nn))                { newsTxt = ShortText(nn, 16) + "  in " + FmtCountdown((int)(nt - TimeTradeServer())); newsC = C_TEXT; }
   else                                     { newsTxt = "NONE (7 DAYS)";  newsC = C_MUTED; }
   DRow("nws", x, y, "News", newsTxt, newsC);                                          y += D_ROW + 6;

   //--- POSITION
   y = DSection("s4", x, y, "POSITION");
   string side = "FLAT", entry = "-", pnl = "-", rmul = "-";
   color sideC = C_MUTED, pnlC = C_MUTED, rC = C_MUTED;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(!g_pos.SelectByIndex(i) || g_pos.Symbol() != _Symbol || g_pos.Magic() != InpMagic) continue;
      bool isLong = g_pos.PositionType() == POSITION_TYPE_BUY;
      side  = StringFormat("%s  %.2f lots", isLong ? "BUY" : "SELL", g_pos.Volume());
      sideC = isLong ? C_GREEN : C_RED;
      entry = DoubleToString(g_pos.PriceOpen(), _Digits) + "  /  " +
              (g_pos.StopLoss() > 0 ? DoubleToString(g_pos.StopLoss(), _Digits) : "-");
      double p = g_pos.Profit() + g_pos.Swap();
      pnl  = FmtSigned(p) + " " + cur; pnlC = PnlColor(p);
      string rk = RiskKey(g_pos.Identifier());
      double risk = GlobalVariableCheck(rk) ? GlobalVariableGet(rk) : 0.0;
      if(risk > 0)
        {
         double mv = isLong ? g_pos.PriceCurrent() - g_pos.PriceOpen() : g_pos.PriceOpen() - g_pos.PriceCurrent();
         rmul = FmtSigned(mv / risk) + " R"; rC = PnlColor(mv);
        }
      break;
     }
   DRow("ps",  x, y, "Side", side, sideC);                                             y += D_ROW;
   DRow("pe",  x, y, "Entry  /  Stop", entry, nPos > 0 ? C_TEXT : C_MUTED);            y += D_ROW;
   DRow("pp",  x, y, "P/L", pnl, pnlC);                                                y += D_ROW;
   DRow("pr",  x, y, "R Multiple", rmul, rC);                                          y += D_ROW + 6;

   //--- footer
   DRect("fl_l", x + D_PAD, y, D_W - 2 * D_PAD, 1, C_LINE, C_LINE);
   DText("ft", x + D_PAD, y + 7, StringFormat("Server %s   |   Risk %.2f%%   |   #%I64u",
         TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES), InpRiskPct, InpMagic), C_MUTED, 7);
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
