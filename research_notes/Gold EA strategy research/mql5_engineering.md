# MQL5 Engineering Best Practices for a Production-Grade XAUUSD Expert Advisor (MT5, 2026)

Note on sourcing: "Cited Findings" come from mql5.com docs, articles, blogs and forum threads fetched 2026-11-27. Code under "Inferences" is engineering synthesis built from the cited APIs. It has not been compiled here. Verify it in MetaEditor and the Strategy Tester.

## 1. CTrade / CPositionInfo / CSymbolInfo usage, retcodes, retries, requotes

### Takeaway
`CTrade::Buy()/Sell()/PositionOpen()` returning `true` only means the request passed structure checks. Every trade call must be followed by `ResultRetcode()` (and `ResultDeal()`/`ResultOrder()`) inspection. Then classify the retcode: retry it (requote, price changed, price off, timeout, too many requests, connection), fix and resend it (invalid fill, invalid stops), or abort (no money, market closed, trade disabled, invalid volume).

### Cited Findings
- `CTrade::Buy(double volume, const string symbol=NULL, double price=0.0, double sl=0.0, double tp=0.0, const string comment="")` returns "true - successful check of the structures". The docs warn: "Successful completion of the Buy(...) method does not always mean successful execution of the trade operation". Confirm with `ResultRetcode()` and `ResultDeal()`. — [CTrade::Buy docs](https://www.mql5.com/en/docs/standardlibrary/tradeclasses/ctrade/ctradebuy)
- CTrade settings methods: `SetExpertMagicNumber`, `SetDeviationInPoints` (max slippage), `SetTypeFilling`, `SetTypeFillingBySymbol`, `SetAsyncMode`, `SetMarginMode`, `LogLevel`. Position ops: `PositionOpen`, `PositionModify` (by symbol or ticket), `PositionClose`, `PositionClosePartial`, `PositionCloseBy`. Result getters: `ResultRetcode`, `ResultRetcodeDescription`, `ResultDeal`, `ResultOrder`, `CheckResult` (copy of the `MqlTradeCheckResult` from the last check). — [CTrade class docs](https://www.mql5.com/en/docs/standardlibrary/tradeclasses/ctrade)
- Trade server return codes (selected): 10004 REQUOTE; 10006 REJECT; 10008 PLACED; 10009 DONE; 10010 DONE_PARTIAL; 10011 ERROR; 10012 TIMEOUT; 10013 INVALID; 10014 INVALID_VOLUME; 10015 INVALID_PRICE; 10016 INVALID_STOPS; 10017 TRADE_DISABLED; 10018 MARKET_CLOSED; 10019 NO_MONEY; 10020 PRICE_CHANGED; 10021 PRICE_OFF (no quotes); 10024 TOO_MANY_REQUESTS; 10025 NO_CHANGES; 10026 SERVER_DISABLES_AT; 10027 CLIENT_DISABLES_AT; 10028 LOCKED; 10029 FROZEN; 10030 INVALID_FILL; 10031 CONNECTION; 10033 LIMIT_ORDERS; 10034 LIMIT_VOLUME; 10036 POSITION_CLOSED; 10038 INVALID_CLOSE_VOLUME; 10039 CLOSE_ORDER_EXIST; 10040 LIMIT_POSITIONS; 10042 LONG_ONLY; 10043 SHORT_ONLY; 10044 CLOSE_ONLY; 10045 FIFO_CLOSE; 10046 HEDGE_PROHIBITED. (The page lists no 10005 or 10037.) — [Trade Server Return Codes](https://www.mql5.com/en/docs/constants/errorswarnings/enum_trade_return_codes)
- Sending a modification with unchanged SL/TP/price returns `TRADE_RETCODE_NO_CHANGES` (10025). Compare the new values with the current ones (to within a point) before calling `PositionModify`/`OrderModify`. The article provides `OrderModifyCheck()`/`PositionModifyCheck()` helpers. — [MQL5 article 2555: checks before Market publication](https://www.mql5.com/en/articles/2555)

### Inferences
- Retcode policy for a gold EA, where XAUUSD moves fast and requotes and price-changed results are common around news:
  - **Success:** 10009 DONE, 10008 PLACED (pending), 10010 DONE_PARTIAL (then re-read the position volume).
  - **Transient, so refresh the price and retry (max about 3 attempts, Sleep 200-500 ms live, no sleep in the tester):** 10004, 10020, 10021, 10012, 10024, 10028, 10031, 10011.
  - **Fixable, so correct and resend once:** 10030 INVALID_FILL (switch filling mode), 10016 INVALID_STOPS (widen to the stops level), 10014 INVALID_VOLUME (renormalize).
  - **Fatal, so stop and log:** 10019, 10018, 10017, 10026, 10027, 10033, 10034, 10040, 10044, 10046.
- Pattern:
```mql5
#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\SymbolInfo.mqh>
CTrade trade; CPositionInfo pos; CSymbolInfo sym;

bool IsRetryable(uint rc){
   return rc==TRADE_RETCODE_REQUOTE||rc==TRADE_RETCODE_PRICE_CHANGED||rc==TRADE_RETCODE_PRICE_OFF||
          rc==TRADE_RETCODE_TIMEOUT||rc==TRADE_RETCODE_TOO_MANY_REQUESTS||rc==TRADE_RETCODE_CONNECTION||
          rc==TRADE_RETCODE_LOCKED||rc==TRADE_RETCODE_ERROR;
}
bool OpenWithRetry(ENUM_ORDER_TYPE type,double lots,double sl,double tp,string cmt){
   for(int i=0;i<3;i++){
      if(!sym.RefreshRates()) { Sleep(100); continue; }
      double price = (type==ORDER_TYPE_BUY)? sym.Ask() : sym.Bid();
      bool sent = trade.PositionOpen(_Symbol,type,lots,price,sl,tp,cmt);
      uint rc = trade.ResultRetcode();
      if(sent && (rc==TRADE_RETCODE_DONE||rc==TRADE_RETCODE_PLACED||rc==TRADE_RETCODE_DONE_PARTIAL)) return true;
      PrintFormat("Open fail try %d rc=%u %s",i,rc,trade.ResultRetcodeDescription());
      if(!IsRetryable(rc)) return false;
      if(!MQLInfoInteger(MQL_TESTER)) Sleep(300);
   }
   return false;
}
```
- Call `sym.Name(_Symbol)` in OnInit and `sym.RefreshRates()` before every price read. Use `pos.SelectByIndex(i)` plus `pos.Magic()==InpMagic && pos.Symbol()==_Symbol` filtering for position loops. Iterate positions **backwards** (`for(i=PositionsTotal()-1;i>=0;i--)`) when closing, because indexes shift.
- For gold, set `trade.SetDeviationInPoints()` explicitly. XAUUSD points are usually 0.01 (2-digit) or 0.001 (3-digit), so a deviation of 30 points is about $0.30 on a 2-digit quote. Scale it from `_Point` rather than hard-coding.

### Gaps
- I found no official MetaQuotes guidance on the recommended number of retries or the sleep interval. The numbers above are engineering convention.
- I did not fetch the full `CTrade::PositionOpen` / `PositionModify` pages. The return semantics are assumed to match `Buy` ("structures checked").

## 2. Order filling modes and auto-detection per broker

### Takeaway
Read `SYMBOL_FILLING_MODE` (bit flags FOK=1, IOC=2, BOC=4) and `SYMBOL_TRADE_EXEMODE`. Under Market Execution, RETURN is never allowed, and you must use a flagged FOK or IOC. Pending orders should use RETURN. `CTrade::SetTypeFillingBySymbol()` automates this, preferring FOK when both FOK and IOC are allowed. A 10030 fallback is still prudent.

### Cited Findings
- `SYMBOL_FILLING_FOK` (1) means the order fills only in full. `SYMBOL_FILLING_IOC` (2) fills what is available and cancels the rest. `SYMBOL_FILLING_BOC` (4) is Book-or-Cancel (passive, limit/stop-limit only). `ORDER_FILLING_RETURN` has no flag: the remainder of a partial fill is "not canceled but processed further". — [Symbol properties docs](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants)
- Support matrix (FOK/IOC/RETURN): Instant = always/always/always; Request = always/always/always; **Market = per symbol flag / per symbol flag / disabled**; Exchange = per flag / per flag / always. If no filling type is set in OrderSend, RETURN is set automatically. Pending orders should use RETURN regardless of execution mode. — [Symbol properties docs](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants)
- The official check helper: `bool IsFillingTypeAllowed(string symbol,int fill_type){ int filling=(int)SymbolInfoInteger(symbol,SYMBOL_FILLING_MODE); return((filling&fill_type)==fill_type); }` — [Symbol properties docs](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants)
- `CTrade::SetTypeFillingBySymbol(symbol)` sets the policy from the symbol's `SYMBOL_FILLING_MODE`. It returns false if none is suitable, and when both FOK and IOC are allowed it sets ORDER_FILLING_FOK. — [SetTypeFillingBySymbol docs](https://www.mql5.com/en/docs/standardlibrary/tradeclasses/ctrade/ctradesettypefillingbysymbol)

### Inferences
```mql5
ENUM_ORDER_TYPE_FILLING DetectFilling(string s){
   long fm = SymbolInfoInteger(s,SYMBOL_FILLING_MODE);
   long ex = SymbolInfoInteger(s,SYMBOL_TRADE_EXEMODE);
   if((fm & SYMBOL_FILLING_FOK)==SYMBOL_FILLING_FOK) return ORDER_FILLING_FOK;
   if((fm & SYMBOL_FILLING_IOC)==SYMBOL_FILLING_IOC) return ORDER_FILLING_IOC;
   if(ex!=SYMBOL_TRADE_EXECUTION_MARKET) return ORDER_FILLING_RETURN;
   return ORDER_FILLING_IOC; // last resort; expect 10030 handling
}
// OnInit: trade.SetTypeFilling(DetectFilling(_Symbol));  // or trade.SetTypeFillingBySymbol(_Symbol)
```
- On a 10030 result, cycle through FOK, then IOC, then RETURN and resend once. Many retail gold brokers (ECN/STP) use Market Execution with IOC only, and FOK-preferring defaults can fail there.
- IOC can leave a partial fill (10010). Re-query the actual position volume before you compute SL/TP risk.

### Gaps
- The docs describe the selection logic of `SetTypeFillingBySymbol` only for the "FOK and IOC both allowed" case. Its other branches were not documented on the fetched page.

## 3. Stops level, freeze level, volume normalization, risk-% lot sizing

### Takeaway
Validate SL/TP against `SYMBOL_TRADE_STOPS_LEVEL` (measured from Bid for buys and Ask for sells on market positions) and modifications against `SYMBOL_TRADE_FREEZE_LEVEL`. Normalize lots by flooring to `SYMBOL_VOLUME_STEP` with an epsilon, then clamp to min/max/limit. Compute the per-lot loss with `OrderCalcProfit()` rather than trusting `SYMBOL_TRADE_TICK_VALUE`, and check margin with `OrderCalcMargin()` against free margin.

### Cited Findings
- `SYMBOL_TRADE_STOPS_LEVEL` is the "minimal indention in points from the current close price to place Stop orders". `SYMBOL_TRADE_FREEZE_LEVEL` is the distance in points within which trade operations are frozen. — [Symbol properties docs](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants)
- Stops-level rules for market positions:
  - Buy: `TP - Bid >= level` and `Bid - SL >= level`.
  - Sell: `Ask - TP >= level` and `SL - Ask >= level`.
  - Pending orders measure from the open price.
  - Violation gives "[invalid stops]", error 4756 / retcode 10016.
  — [Article 2555](https://www.mql5.com/en/articles/2555)
- Freeze-level rules (modification blocked when inside):
  - Buy Limit: `Ask - Open >= level`.
  - Buy Stop: `Open - Ask >= level`.
  - Sell Limit: `Open - Bid >= level`.
  - Sell Stop: `Bid - Open >= level`.
  - Buy position: `TP - Bid >= level` and `Bid - SL >= level`.
  - Sell position: `Ask - TP >= level` and `SL - Ask >= level`.
  — [Article 2555](https://www.mql5.com/en/articles/2555)
- Volume check (`CheckVolumeValue`): check against `SYMBOL_VOLUME_MIN`, `SYMBOL_VOLUME_MAX` and `SYMBOL_VOLUME_STEP`, and verify that `volume/step` is a whole number to within 0.0000001. — [Article 2555](https://www.mql5.com/en/articles/2555)
- `SYMBOL_VOLUME_LIMIT` is the maximum aggregate volume of position plus pending orders in one direction (0 means no limit, so use VOLUME_MAX). `NewOrderAllowedVolume()` subtracts the open and pending volume from it. — [Symbol properties docs](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants); [Article 2555](https://www.mql5.com/en/articles/2555)
- `SYMBOL_TRADE_TICK_VALUE` equals `SYMBOL_TRADE_TICK_VALUE_PROFIT`. A separate `SYMBOL_TRADE_TICK_VALUE_LOSS` exists, and `SYMBOL_TRADE_TICK_SIZE` is the minimal price change. — [Symbol properties docs](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants)
- `bool OrderCalcProfit(ENUM_ORDER_TYPE action, string symbol, double volume, double price_open, double price_close, double& profit)` estimates profit in account currency under current market conditions and returns false on error (check `GetLastError()`). The docs don't say whether commission or swap is included. — [OrderCalcProfit docs](https://www.mql5.com/en/docs/trading/ordercalcprofit)
- `CheckMoneyForTrade(symb, lots, type)` uses Ask for buys and Bid for sells, calls `OrderCalcMargin()`, and compares the result with `AccountInfoDouble(ACCOUNT_MARGIN_FREE)`. If margin exceeds free margin, log and skip. — [Article 2555](https://www.mql5.com/en/articles/2555)
- Blog claim (single source, community author): on MetaQuotes-Demo, XAUUSD had contract size 100, tick size 0.01 and a reported tick value of 0.1, against an expected 1.0. Sizing with the raw tick value produced 3.33 lots instead of 0.33 for a $100 risk over a 300-point stop. The author recommends getting the point value from `OrderCalcProfit` with a 1000-point probe, falling back to tick value, logging disagreements over 5%, treating a 0 result as "not ready", always rounding **down** with a 1e-8 epsilon (because 0.29/0.01 = 28.999999999999996), capping at VOLUME_MAX, and warning when VOLUME_MIN exceeds the budget. — [MQL5 blog 779105](https://www.mql5.com/en/blogs/post/779105). Forum advice similarly recommends OrderCalcProfit over hand-built tick math — [forum 439053](https://mql5.com/en/forum/439053). Other blog posts suggest using `SYMBOL_TRADE_TICK_VALUE_LOSS` for stop-based sizing — [blog 779557](https://www.mql5.com/en/blogs/post/779557).

### Inferences
```mql5
double NormalizeLots(string s,double lots){
   double step=SymbolInfoDouble(s,SYMBOL_VOLUME_STEP), vmin=SymbolInfoDouble(s,SYMBOL_VOLUME_MIN),
          vmax=SymbolInfoDouble(s,SYMBOL_VOLUME_MAX), vlim=SymbolInfoDouble(s,SYMBOL_VOLUME_LIMIT);
   if(vlim>0) vmax=MathMin(vmax,vlim);           // also subtract existing same-direction volume if needed
   lots=MathMin(lots,vmax);
   lots=MathFloor(lots/step+1e-8)*step;          // round DOWN
   if(lots<vmin) return 0.0;                     // caller: skip trade (safer than forcing min lot)
   int digits=(int)MathMax(0,-MathFloor(MathLog10(step)+1e-9));
   return NormalizeDouble(lots,digits);
}
double LotsForRisk(string s,ENUM_ORDER_TYPE type,double entry,double sl,double riskPct){
   double riskMoney=AccountInfoDouble(ACCOUNT_EQUITY)*riskPct/100.0;
   double lossPerLot=0.0;
   if(!OrderCalcProfit(type,s,1.0,entry,sl,lossPerLot) || lossPerLot==0.0){
      double ts=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_SIZE), tv=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE_LOSS);
      if(ts<=0||tv<=0) return 0.0;
      lossPerLot=-(MathAbs(entry-sl)/ts)*tv;
   }
   lossPerLot=MathAbs(lossPerLot);               // OrderCalcProfit returns negative for a loss
   if(lossPerLot<=0) return 0.0;
   double lots=NormalizeLots(s,riskMoney/lossPerLot);
   double margin;                                 // margin check
   double px=(type==ORDER_TYPE_BUY)?SymbolInfoDouble(s,SYMBOL_ASK):SymbolInfoDouble(s,SYMBOL_BID);
   if(lots>0 && OrderCalcMargin(type,s,lots,px,margin) && margin>AccountInfoDouble(ACCOUNT_MARGIN_FREE)) return 0.0;
   return lots;
}
```
- Optionally include round-trip commission in `lossPerLot`. OrderCalcProfit does not document including it, and gold ECN commissions can be material.
- Stops-level distance in price is `SymbolInfoInteger(s,SYMBOL_TRADE_STOPS_LEVEL)*_Point`. A value of 0 often means a floating level, so add a spread-based buffer (for example `max(stopsLevel, 2*spread)`). XAUUSD spreads widen sharply at rollover and on news.
- Normalize prices to tick size, not just `_Digits`: `MathRound(price/tickSize)*tickSize`. Some brokers quote gold with a tick size larger than the point.

### Gaps
- The XAUUSD tick-value mismatch is a single community blog example and was not independently verified on official docs. Log both values on your broker at startup.
- The OrderCalcProfit docs are silent on tester behavior and commissions.

## 4. New-bar detection, no look-ahead/repainting, indicator handle lifecycle

### Takeaway
Detect new bars by comparing `iTime(_Symbol,PERIOD,0)` with a stored value, and run signal logic only once per bar using closed-bar data (index 1). Create indicator handles once in OnInit, check them against `INVALID_HANDLE`, read them with `CopyBuffer` after checking `BarsCalculated`, and release them in OnDeinit.

### Cited Findings
- Community-standard new-bar pattern: store the bar-0 open time in a static (or global) `datetime` and treat a change as a new bar. Handle the first call (stored placeholder `WRONG_VALUE` or 0), because the EA may attach mid-bar. Compute the flag once per tick and reuse it, since calling the function twice resets its state. MQL5 has no built-in new-bar event. — [forum 5762 "How to detect a new bar"](https://www.mql5.com/en/forum/5762); [forum 432742](https://mql5.com/en/forum/432742); [CodeBase 39103](https://www.mql5.com/en/code/39103)
- `CopyBuffer(handle, buffer_num, start_pos, count, buffer[])` (plus by-date variants) returns the number of elements copied or -1 on error. `start_pos` 0 is the **current (forming) bar**. In an EA, the call waits for the data to be built or downloaded and returns what is ready at timeout. In an indicator, it returns -1 immediately and builds in the background. The doc example checks `BarsCalculated(handle)` before copying and creates the handle in OnInit. — [CopyBuffer docs](https://www.mql5.com/en/docs/series/copybuffer)
- Indicator buffers are not available until after chart initialization, so reading them in OnInit fails. Check `ArraySize()` and returned counts (CopyTicks/CopyBuffer can return fewer than requested), and ensure enough history exists. Otherwise request the data and exit the tick. — [Article 2555](https://www.mql5.com/en/articles/2555)

### Inferences
```mql5
input ENUM_TIMEFRAMES InpTF=PERIOD_M15;
int hATR=INVALID_HANDLE, hMA=INVALID_HANDLE;
datetime g_lastBar=0;
int OnInit(){
   hATR=iATR(_Symbol,InpTF,14); hMA=iMA(_Symbol,InpTF,50,0,MODE_EMA,PRICE_CLOSE);
   if(hATR==INVALID_HANDLE||hMA==INVALID_HANDLE) return INIT_FAILED;
   return INIT_SUCCEEDED;
}
void OnDeinit(const int r){ IndicatorRelease(hATR); IndicatorRelease(hMA); }
bool IsNewBar(){
   datetime t=iTime(_Symbol,InpTF,0);
   if(t==0) return false;                 // history not ready
   if(g_lastBar==0){ g_lastBar=t; return false; } // skip mid-bar attach
   if(t!=g_lastBar){ g_lastBar=t; return true; }
   return false;
}
void OnTick(){
   if(!IsNewBar()) { ManageOpenPositions(); return; }
   if(BarsCalculated(hATR)<20 || BarsCalculated(hMA)<60) return;
   double atr[], ma[]; ArraySetAsSeries(atr,true); ArraySetAsSeries(ma,true);
   if(CopyBuffer(hATR,0,1,3,atr)!=3 || CopyBuffer(hMA,0,1,3,ma)!=3) return; // start_pos=1 -> closed bars only
   double c1=iClose(_Symbol,InpTF,1);    // closed bar
   // signal from atr[0]/ma[0]/c1 (all bar index 1) -> no repaint
}
```
- No look-ahead: never base entry signals on bar 0 values (close, high, low or indicator values still change). Use index 1 and above. For multi-timeframe filters, a higher-TF bar 1 is closed, but its values are only valid after that bar closed. Avoid `iClose(H4,0)`.
- Beware custom indicators with repainting (ZigZag, fractals at index 0-2). Fractals need 2 bars to the right, so use index 3 or higher.
- Use `ArraySetAsSeries(buf,true)` so that buf[0] is the most recent copied bar.

### Gaps
- No official MetaQuotes doc mandates the iTime pattern. It is community consensus.

## 5. Netting vs hedging, magic numbers, multiple positions

### Takeaway
Detect the account mode with `ACCOUNT_MARGIN_MODE`. On netting accounts there is one position per symbol, and opposite orders reduce or reverse it. On hedging accounts, multiple tickets coexist, and you must filter by magic and symbol and manage per ticket. Respect `ACCOUNT_FIFO_CLOSE` and the hedge-prohibited and limit retcodes.

### Cited Findings
- `ENUM_ACCOUNT_MARGIN_MODE` values:
  - `ACCOUNT_MARGIN_MODE_RETAIL_NETTING`: one position per symbol.
  - `ACCOUNT_MARGIN_MODE_EXCHANGE`: exchange markets.
  - `ACCOUNT_MARGIN_MODE_RETAIL_HEDGING`: multiple positions per symbol, with margin using SYMBOL_MARGIN_HEDGED.
  - Related properties: `ACCOUNT_HEDGE_ALLOWED`, `ACCOUNT_FIFO_CLOSE` (always false for non-hedging modes), `ACCOUNT_LIMIT_ORDERS`, `ACCOUNT_TRADE_ALLOWED`, `ACCOUNT_TRADE_EXPERT`.
  — [Account properties docs](https://www.mql5.com/en/docs/constants/environment_state/accountinformation)
- `SYMBOL_ORDER_CLOSEBY` (64) is set for hedging accounts and allows closing a position with an opposite one. — [Symbol properties docs](https://www.mql5.com/en/docs/constants/environment_state/marketinfoconstants)
- Server retcodes relevant here: 10040 LIMIT_POSITIONS, 10045 FIFO_CLOSE, 10046 HEDGE_PROHIBITED, 10039 CLOSE_ORDER_EXIST. — [Return codes](https://www.mql5.com/en/docs/constants/errorswarnings/enum_trade_return_codes)
- On hedging accounts, volume-limit checks must iterate all positions for the symbol. — [Article 2555](https://www.mql5.com/en/articles/2555)

### Inferences
- Use a unique `InpMagic` per strategy/timeframe instance and call `trade.SetExpertMagicNumber(InpMagic)` in OnInit. On netting accounts the position magic is that of the opening deal. Another EA or a manual trade on XAUUSD will merge into the same position, so a netting-mode EA should refuse to trade (or warn) if a foreign position exists on the symbol.
- Close by ticket (`trade.PositionClose(ticket)`) on hedging accounts. `PositionClose(symbol)` closes the first match only. With FIFO-close, close the oldest ticket first.
- Count your own positions:
```mql5
int MyPositions(){ int n=0; for(int i=PositionsTotal()-1;i>=0;i--) if(pos.SelectByIndex(i) && pos.Symbol()==_Symbol && pos.Magic()==InpMagic) n++; return n; }
```

### Gaps
- I did not fetch detailed MetaQuotes guidance on netting-mode reversal semantics for this note.

## 6. OnTester custom criteria and OnTradeTransaction

### Takeaway
Return a custom fitness from `OnTester()` built from `TesterStatistics()`, which is valid only in OnTester/OnDeinit in the tester. Use `OnTradeTransaction` for fill and close bookkeeping. Its ordering is not guaranteed, and the queue holds 1024 elements, so keep the handler fast and re-read state from history.

### Cited Findings
- `double TesterStatistics(ENUM_STATISTICS id)` "can be called inside OnTester() or OnDeinit() in the tester. In other cases the result is undefined." The doc example returns `STAT_PROFIT_FACTOR` from OnTester. — [TesterStatistics docs](https://www.mql5.com/en/docs/common/testerstatistics)
- Useful IDs:
  - Profit: STAT_PROFIT, STAT_GROSS_PROFIT/LOSS, STAT_PROFIT_FACTOR (DBL_MAX if gross loss is 0), STAT_RECOVERY_FACTOR (net profit / STAT_BALANCE_DD), STAT_SHARPE_RATIO, STAT_EXPECTED_PAYOFF.
  - Drawdown: STAT_EQUITY_DD, STAT_EQUITYDD_PERCENT, STAT_EQUITY_DDREL_PERCENT, STAT_BALANCE_DDREL_PERCENT.
  - Counts and streaks: STAT_TRADES, STAT_PROFIT_TRADES, STAT_LOSS_TRADES, STAT_MAX_CONLOSSES, STAT_MAX_CONLOSS_TRADES.
  - Other: STAT_MIN_MARGINLEVEL, STAT_CUSTOM_ONTESTER, STAT_COMPLEX_CRITERION.
  — [ENUM_STATISTICS docs](https://www.mql5.com/en/docs/constants/environment_state/statistics)
- OnTradeTransaction:
  - The arrival order of transactions is not guaranteed.
  - The queue is 1024 elements, and a slow handler can lose old ones.
  - Account state can change while the handler runs.
  - For deals, use `HistoryDealSelect(trans.deal)` and then `HistoryDealGet*`.
  - The request and result parameters are filled only for `TRADE_TRANSACTION_REQUEST`.
  - One OnTrade corresponds to one or more OnTradeTransaction calls, and you can't assume "one request, one Trade event".
  — [OnTradeTransaction docs](https://www.mql5.com/en/docs/event_handlers/ontradetransaction)

### Inferences
```mql5
double OnTester(){
   double trades=TesterStatistics(STAT_TRADES);
   double pf=TesterStatistics(STAT_PROFIT_FACTOR);
   double dd=TesterStatistics(STAT_EQUITY_DDREL_PERCENT);
   double rf=TesterStatistics(STAT_RECOVERY_FACTOR);
   double profit=TesterStatistics(STAT_PROFIT);
   if(trades<100 || profit<=0) return 0.0;        // penalize low-sample/losing sets
   if(pf==DBL_MAX) pf=10.0;
   return rf * MathMin(pf,5.0) * MathSqrt(trades) / (1.0+dd);  // example composite; tune
}
void OnTradeTransaction(const MqlTradeTransaction& t,const MqlTradeRequest& rq,const MqlTradeResult& rs){
   if(t.type!=TRADE_TRANSACTION_DEAL_ADD) return;
   if(!HistoryDealSelect(t.deal)) return;
   if(HistoryDealGetInteger(t.deal,DEAL_MAGIC)!=InpMagic) return;
   long entry=HistoryDealGetInteger(t.deal,DEAL_ENTRY);
   if(entry==DEAL_ENTRY_OUT || entry==DEAL_ENTRY_OUT_BY){
      double pnl=HistoryDealGetDouble(t.deal,DEAL_PROFIT)+HistoryDealGetDouble(t.deal,DEAL_SWAP)+HistoryDealGetDouble(t.deal,DEAL_COMMISSION);
      // update daily-loss counter / consecutive-loss breaker here
   }
}
```
- Guard against overfitting by requiring a minimum trade count in OnTester and by preferring drawdown-adjusted criteria (recovery factor, PF/DD) over raw profit. For gold, also forward-test (the tester's forward period) and use "Every tick based on real ticks", because spread variation dominates gold scalping results.

### Gaps
- The formulas for STAT_SHARPE_RATIO, STAT_EXPECTED_PAYOFF and STAT_COMPLEX_CRITERION are not given on the docs page.

## 7. MQL5 Market validation failures and how to pass

### Takeaway
The automated validator runs the EA on several symbols and timeframes, often with tiny deposits. It fails EAs that trade without margin checks, send invalid volumes or stops, modify without changes, divide by zero, index out of range, or import DLLs. Guard every order with money, volume, stops/freeze and order-limit checks, and fail gracefully (skip the trade) rather than sending a bad request.

### Cited Findings
- The required checks (article 2555):
  1. Sufficient money via `OrderCalcMargin` against free margin. Test with a deposit as small as 1 USD.
  2. Volume min/max/step.
  3. `ACCOUNT_LIMIT_ORDERS` against `OrdersTotal()`.
  4. `SYMBOL_VOLUME_LIMIT`.
  5. Stops level.
  6. Freeze level.
  7. Enough quote history, including when timeframes or symbols change.
  8. Array out of range (indicator buffers aren't ready in OnInit, and CopyTicks can return fewer items).
  9. Zero divide.
  10. No-change modifications (10025).
  11. No DLL imports or external EX5 calls, and `iCustom` indicators bundled as resources.
  12. Avoid runtime errors 4001-4003, 4516, 4602, 4808-4811, 5030, 5031, 5038, 5039.
  13. CPU/memory, checked with `GetMicrosecondCount()`, `MQL_MEMORY_USED` and the Profiler.
  — [Article 2555](https://www.mql5.com/en/articles/2555)
- Market-closed and trade-disabled states surface as retcodes 10018 MARKET_CLOSED, 10017 TRADE_DISABLED and 10044 CLOSE_ONLY. — [Return codes](https://www.mql5.com/en/docs/constants/errorswarnings/enum_trade_return_codes)

### Inferences
- Pre-trade gate (call before every OrderSend):
  - `TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && MQLInfoInteger(MQL_TRADE_ALLOWED) && AccountInfoInteger(ACCOUNT_TRADE_EXPERT)`.
  - `SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_FULL` (or LONGONLY/SHORTONLY as appropriate).
  - The session is open per `SymbolInfoSessionTrade()` for the current weekday and server time.
  - Lots > 0 after normalization, the margin check passes, SL/TP pass the stops level, and pending orders are below the order limit.
  - Optionally `OrderCheck()` to get `MqlTradeCheckResult.retcode` without sending.
- The validator may run the EA on symbols other than XAUUSD (for example EURUSD). Don't hard-code `"XAUUSD"`. Use `_Symbol` and derive all distances from ATR or `_Point`. Broker suffixes (`XAUUSD.m`, `GOLD`) also break hard-coded names.
- With a tiny deposit, the computed lot falls below VOLUME_MIN, so the EA must **skip** the trade (print "not enough money") rather than force the minimum lot. Forcing it causes "not enough money" failures.
- `OnInit` should not return `INIT_FAILED` merely because the symbol is not gold. That fails validation. Degrade gracefully instead.

### Gaps
- The current 2026 validator's exact symbol and timeframe set and its deposit sizes are not published in the fetched sources. Article 2555 is older (2016-era) but still referenced as canonical. I found no newer official checklist.

## 8. Server time vs GMT, DST

### Takeaway
MQL5 has no API reporting the broker time zone or DST rule. Live, compute the offset as `TimeTradeServer()-TimeGMT()`. In the Strategy Tester, `TimeGMT()==TimeTradeServer()`, so you must supply the offset and DST rule as inputs or infer them from the weekly close. Gold session filters (London/NY open) are off by an hour in the European-vs-US DST mismatch weeks unless handled.

### Cited Findings
- `TimeGMT()` "Returns the GMT, which is calculated taking into account the DST switch by the local time" of the terminal PC. "During testing in the strategy tester, TimeGMT() is always equal to TimeTradeServer() simulated server time." — [TimeGMT docs](https://www.mql5.com/en/docs/dateandtime/timegmt)
- An article on a DST-aware session clock notes that MQL5 has no built-in function reporting the broker's time zone or DST state. Its include file takes the broker DST schedule and winter offset as inputs. — [Article 22049](https://www.mql5.com/en/articles/22049); see also [Article 16171 "Monochronic Trading Part 1"](https://www.mql5.com/en/articles/16171)
- Tester workaround (forum): FX and gold close on Friday at 17:00 New York time. Over the last 45 days, have each weekend gap "vote" for the whole-hour offset that puts the last pre-weekend bar at 17:00 NY (with US DST), and take the mode. Recalculate daily, not once in OnInit. Live, use `TimeTradeServer()-TimeGMT()` rounded to 30 minutes. Fall back to the "NY close = midnight server" convention (GMT+3 in US summer, GMT+2 in winter). A manual override input should take precedence. One caveat is that the vote lags after DST changes. — [forum 518277](https://www.mql5.com/en/forum/518277)
- CodeBase 48291 provides a TimeGMT fix for the tester and notes that instruments like XAUUSD can shift DST by an hour relative to Forex symbols in the tester. — [CodeBase 48291](https://www.mql5.com/en/code/48291)
- The EU vs US DST switch dates differ (late October to early November, and in March), which shifts session windows on GMT+2/+3 servers in those weeks. — [forum 517402](https://www.mql5.com/en/forum/517402)
- The GMT offset can be deduced from MQL, but DST generally cannot, so ask the broker. — [forum 427917](https://www.mql5.com/en/forum/427917)

### Inferences
- Implement `ServerToUTC(datetime server)` with inputs `InpBrokerWinterOffset` (for example +2) and `InpBrokerDST` (enum None/US/EU). Compute US DST (second Sunday in March to first Sunday in November) and EU DST (last Sunday in March to last Sunday in October) in code, and define London/NY session windows in UTC, or in local London/NY time with their own DST rules.
- Never use `TimeLocal()` or `TimeGMT()` for trading logic in backtests. Use `TimeCurrent()` (last tick server time) with a computed offset.
- For gold, avoid trading the daily rollover/maintenance break (typically right around server midnight on GMT+2/+3 brokers, when spreads spike). Check `SymbolInfoSessionTrade()` for exact per-broker session times instead of assuming them.

### Gaps
- The exact gold daily break window per broker is not documented in the fetched sources. Read `SymbolInfoSessionTrade()` at runtime.
- The claim that XAUUSD shifts DST relative to FX in the tester (CodeBase 48291) comes from a search summary only. The page was not fetched in full.
