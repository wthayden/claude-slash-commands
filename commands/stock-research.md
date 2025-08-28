# Stock Research Command

Research and analyze stocks with comprehensive market data, financial metrics, and technical indicators.

## Usage
```
/stock-research [TICKER] [OPTIONS]
```

## Core Functionality

### 1. Company Overview
- Fetch basic company information
- Business description and sector/industry classification
- Market capitalization and employee count
- Headquarters location and founding date

### 2. Financial Data
- Current stock price and day's trading range
- 52-week high/low
- Volume and average volume
- P/E ratio, EPS, dividend yield
- Market cap and enterprise value

### 3. Financial Statements
- Income statement (revenue, profit margins, earnings)
- Balance sheet (assets, liabilities, equity)
- Cash flow statement
- Key ratios (ROE, ROA, debt-to-equity)

### 4. Technical Analysis
- Moving averages (20, 50, 200-day)
- RSI (Relative Strength Index)
- MACD indicators
- Bollinger Bands
- Support and resistance levels

### 5. News & Sentiment
- Recent news headlines
- Analyst ratings and price targets
- Insider trading activity
- Social media sentiment trends

### 6. Peer Comparison
- Compare against sector peers
- Relative valuation metrics
- Performance benchmarking

## Options
- `--period [1d|1w|1m|3m|6m|1y|5y]` - Historical data period
- `--compare [TICKERS]` - Compare with other stocks
- `--news` - Include recent news analysis
- `--technical` - Extended technical analysis
- `--fundamentals` - Deep dive into financials
- `--export [format]` - Export data (csv, json, pdf)

## Data Sources
The command will search for and aggregate data from:
- Financial APIs (when available)
- Public financial statements
- Market data providers
- News aggregators
- SEC filings

## Example Workflows

### Basic Research
```
/stock-research AAPL
```

### Comparative Analysis
```
/stock-research MSFT --compare AAPL,GOOGL,AMZN --period 1y
```

### Technical Trading Setup
```
/stock-research SPY --technical --period 3m
```

### Fundamental Investment Analysis
```
/stock-research BRK-B --fundamentals --news
```

## Output Format
The command generates a comprehensive report including:
1. Executive summary with key metrics
2. Visual charts for price history and indicators
3. Tabulated financial data
4. Risk assessment and considerations
5. Recent developments and catalysts

## Implementation Notes
- Handles rate limiting gracefully
- Caches data to minimize API calls
- Provides fallback data sources
- Includes disclaimer about investment advice
- Timestamps all data for accuracy

## Error Handling
- Validates ticker symbols
- Handles market closure times
- Manages missing data gracefully
- Provides clear error messages

## Extensions
The command can be extended to support:
- Options chain analysis
- Earnings calendar integration
- Economic indicator correlation
- Portfolio analysis
- Real-time alerts