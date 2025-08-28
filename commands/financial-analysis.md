# Financial Analysis Command

This command aggregates QuickBooks financial data and generates comprehensive financial trend analysis similar to how the app processes and visualizes financial performance.

## Usage

```
/financial-analysis [options]
```

## Options

- `--report-type <type>` - Type of financial report to analyze
  - `profit-and-loss` (default) - P&L statement analysis
  - `balance-sheet` - Balance sheet trends
  - `cash-flow` - Cash flow analysis
  - `trial-balance` - Trial balance comparison
  - `custom` - Custom report selection

- `--period <period>` - Time period for analysis
  - `last-6-months` (default)
  - `last-12-months`
  - `last-quarter`
  - `this-year`
  - `custom-range`

- `--frequency <frequency>` - Data aggregation frequency
  - `monthly` (default)
  - `quarterly`
  - `annual`
  - `weekly`

- `--metrics <metrics>` - Comma-separated list of metrics to analyze
  - For P&L: `revenue,cogs,gross-profit,operating-expenses,net-profit`
  - For Balance Sheet: `assets,liabilities,equity`
  - For Cash Flow: `operating,investing,financing`

- `--departments <departments>` - Comma-separated list of department IDs to filter
- `--classes <classes>` - Comma-separated list of class IDs to filter
- `--comparison` - Enable period-over-period comparison
- `--trends` - Calculate trend lines and growth rates
- `--export <format>` - Export results (json, csv, markdown)
- `--visualize` - Generate ASCII charts in terminal

## Examples

### Basic P&L Analysis
```
/financial-analysis --report-type profit-and-loss --period last-6-months
```

### Department Comparison
```
/financial-analysis --departments Charlotte,Raleigh --comparison --trends
```

### Custom Metrics with Export
```
/financial-analysis --metrics revenue,gross-profit --period last-12-months --export csv
```

### Multi-dimensional Analysis
```
/financial-analysis --report-type profit-and-loss --departments all --classes all --frequency quarterly --trends
```

## Implementation Details

The command follows the same data flow as the app:

1. **Data Fetching**: Uses QuickBooks API to fetch financial reports
2. **Aggregation**: Applies frequency-based grouping (monthly, quarterly, etc.)
3. **Transformation**: Converts QuickBooks format to chart-ready data points
4. **Analysis**: Calculates trends, growth rates, and comparisons
5. **Output**: Formats results for display or export

## Agent Integration

This command spawns a `researcher` agent that:
- Fetches data using QuickBooks service patterns
- Transforms data using the app's chart adapters
- Performs trend analysis and calculations
- Generates insights and recommendations
- Formats output based on user preferences

## Related Commands

- `/quickbooks-sync` - Sync latest data from QuickBooks
- `/financial-dashboard` - Generate interactive dashboard
- `/budget-analysis` - Compare actuals vs budget
- `/forecast` - Generate financial forecasts