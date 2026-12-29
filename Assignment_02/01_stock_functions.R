# AI assistance: ChatGPT GPT-6.2, December 29, 2026.
# Drafted functions for the assignment; review and verify on the student's PC.
# Data source: Yahoo Finance via quantmod; USD closing prices.

load_stock_data <- function(portfolio_file = "portfolio.txt",
                            from = "2025-01-01", to = "2025-12-31") {
  if (!file.exists(portfolio_file)) stop("Portfolio file not found.")
  symbols <- unique(toupper(trimws(readLines(portfolio_file, warn = FALSE))))
  symbols <- symbols[nzchar(symbols)]
  if (!length(symbols)) stop("Portfolio is empty.")
  from <- as.Date(from)
  to <- as.Date(to)
  if (is.na(from) || is.na(to) || from > to) stop("Invalid date range.")
  results <- setNames(vector("list", length(symbols)), symbols)
  for (symbol in symbols) {
    message("Downloading ", symbol, "...")
    x <- tryCatch(
      quantmod::getSymbols(symbol, src = "yahoo", from = from,
                           to = to + 1, auto.assign = FALSE),
      error = function(e) stop("Download failed for ", symbol,
                               ": ", conditionMessage(e), call. = FALSE))
    df <- data.frame(
      Date = as.Date(zoo::index(x)),
      Open = as.numeric(quantmod::Op(x)),
      High = as.numeric(quantmod::Hi(x)),
      Low = as.numeric(quantmod::Lo(x)),
      Close = as.numeric(quantmod::Cl(x)),
      Volume = as.numeric(quantmod::Vo(x)),
      Adjusted = as.numeric(quantmod::Ad(x))
    )
    df <- df[df$Date >= from & df$Date <= to, ]
    df <- df[order(df$Date), ]
    df <- df[!duplicated(df$Date), ]
    if (!nrow(df)) stop("No records for ", symbol)
    if (any(!is.finite(df$Close))) {
      warning("Dropping invalid close rows for ", symbol)
      df <- df[is.finite(df$Close), ]
    }
    if (!nrow(df)) stop("No valid closing prices for ", symbol)
    rownames(df) <- NULL
    results[[symbol]] <- df
  }
  results
}

# Returns all tied modes rounded to the nearest cent, or NA if no repeats.
price_mode <- function(x) {
  x <- round(x[is.finite(x)], 2)
  if (!length(x)) return(NA_real_)
  values <- unique(x)
  counts <- tabulate(match(x, values))
  if (max(counts) == 1L) return(NA_real_)
  sort(values[counts == max(counts)])
}

calculate_statistics <- function(stock_df, symbol, window = 20L) {
  if (!is.data.frame(stock_df) || !all(c("Date", "Close") %in% names(stock_df))) {
    stop("Date and Close columns are required.")
  }
  if (length(window) != 1L || !is.finite(window) || window < 1 ||
      window != as.integer(window)) stop("Window must be a positive integer.")
  stock_df <- stock_df[order(stock_df$Date), ]
  stock_df <- stock_df[is.finite(stock_df$Close), ]
  if (!nrow(stock_df)) stop("No valid closing prices.")
  close <- stock_df$Close
  stock_df$SMA <- if (length(close) >= window) {
    as.numeric(TTR::SMA(close, n = window))
  } else rep(NA_real_, length(close))
  modes <- price_mode(close)
  summary <- data.frame(
    Symbol = symbol, Observations = length(close),
    Mean = mean(close),
    Mode = if (all(is.na(modes))) "No repeated price" else
      paste(sprintf("%.2f", modes), collapse = ", "),
    Median = median(close), SD = sd(close),
    Latest_SMA = tail(stock_df$SMA, 1),
    stringsAsFactors = FALSE
  )
  list(data = stock_df, statistics = summary, window = window)
}
