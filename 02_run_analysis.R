# AI assistance: ChatGPT GPT-6.2, December 29, 2026.
# Run in the folder containing portfolio.txt and 01_stock_functions.R.
# Internet is required for Yahoo Finance downloads.

required <- c("quantmod", "TTR", "zoo")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required packages: ", paste(missing, collapse = ", "))
source("01_stock_functions.R")

display_stock <- function(result, symbol) {
  cat("\n---", symbol, ": first six records ---\n")
  print(head(result$data))
  cat("\n---", symbol, ": most recent six records ---\n")
  print(tail(result$data))
}

plot_stock <- function(result, symbol) {
  d <- result$data
  plot(d$Date, d$Close, type = "l", col = "#245C86", lwd = 1.5,
       xlab = "Trading date", ylab = "Closing price (USD)",
       main = paste(symbol, "Daily close and", result$window, "day SMA"))
  lines(d$Date, d$SMA, col = "#D97706", lwd = 2)
  legend("topleft", legend = c("Close", paste0("SMA", result$window)),
         col = c("#245C86", "#D97706"), lty = 1, lwd = 2, bty = "n")
}

stock_data <- load_stock_data()
analysis <- lapply(names(stock_data), function(s) calculate_statistics(stock_data[[s]], s))
names(analysis) <- names(stock_data)
statistics <- do.call(rbind, lapply(analysis, function(x) x$statistics))
rownames(statistics) <- NULL

dir.create("outputs", showWarnings = FALSE)
for (s in names(analysis)) {
  display_stock(analysis[[s]], s)
  write.csv(analysis[[s]]$data, file.path("outputs", paste0(s, "_data.csv")),
            row.names = FALSE)
  png(file.path("outputs", paste0(s, "_chart.png")), width = 1200, height = 720,
      res = 120)
  plot_stock(analysis[[s]], s)
  dev.off()
}

cat("\n--- Combined closing-price statistics (USD) ---\n")
print(statistics, row.names = FALSE, digits = 6)
write.csv(statistics, "outputs/stock_statistics.csv", row.names = FALSE)

# Independent computational check: compare the reported SMA to a direct mean
# of the last 20 closing values; test each reported mean/median/SD against R.
cat("\n--- Verification ---\n")
for (s in names(analysis)) {
  result <- analysis[[s]]
  x <- result$data$Close
  ref <- if (length(x) >= result$window) mean(tail(x, result$window)) else NA_real_
  same <- isTRUE(all.equal(result$statistics$Latest_SMA, ref, tolerance = 1e-10))
  stopifnot(same,
            isTRUE(all.equal(result$statistics$Mean, sum(x) / length(x))),
            isTRUE(all.equal(result$statistics$Median, as.numeric(quantile(x, .5)))),
            isTRUE(all.equal(result$statistics$SD,
                             if (length(x) > 1) sqrt(sum((x - mean(x))^2) / (length(x) - 1)) else NA_real_)))
  frequencies <- table(sprintf("%.2f", round(x, 2)))
  expected_mode <- if (max(frequencies) == 1L) "No repeated price" else
    paste(sprintf("%.2f", sort(as.numeric(names(frequencies)[frequencies == max(frequencies)]))), collapse = ", ")
  stopifnot(identical(result$statistics$Mode, expected_mode))
  cat(s, ": comparison checks passed.\n")
}
cat("\nFinished. CSV data, statistics and three charts are in outputs/.\n")
cat("Open outputs/stock_statistics.csv and inspect the values.\n")
# Show the first chart in RStudio's Plots panel as well.
plot_stock(analysis[[1]], names(analysis)[1])
