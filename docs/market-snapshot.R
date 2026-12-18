# Run from the repository root with Rscript docs/market-snapshot.R.
library(grid)
securities <- readr::read_csv("data/combined_master_securities_and_ownership_fixed.csv",
                              show_col_types = FALSE)
projects <- readr::read_csv("data/sbsn_allocation_cleansed.csv", show_col_types = FALSE)
sukuk <- subset(securities, SECURITIES_TYPE == "SUKUK")
monthly <- vapply(split(sukuk$Code, format(sukuk$Date, "%Y-%m")),
                  function(x) length(unique(x)), integer(1))
sectors <- sort(table(projects$Sektor), decreasing = TRUE)
stopifnot(length(monthly) == 24, length(sectors) == 8)

ink <- "#112F44"
muted <- "#456173"
rule <- "#D4E1E5"
teal <- "#067566"
blue <- "#246294"
text_at <- function(x, y, label, size, color = ink, align = "left", bold = FALSE) {
  grid.text(label, x = x, y = y, default.units = "native", just = c(align, "centre"),
            gp = gpar(fontfamily = "sans", fontsize = size, col = color,
                      fontface = if (bold) "bold" else "plain"))
}
line_at <- function(x, y, color = rule, width = 1) {
  grid.lines(x, y, default.units = "native", gp = gpar(col = color, lwd = width))
}

ragg::agg_png("docs/market-snapshot.png", width = 2160, height = 840,
              res = 144, background = "#FAFCFD")
grid.newpage()
pushViewport(viewport(xscale = c(0, 1080), yscale = c(0, 420)))
text_at(36, 385, "SUKUK  /  INDONESIA", 15, teal, bold = TRUE)
text_at(1044, 385, "JAN 2023  -  DEC 2024", 14, muted, "right", TRUE)
line_at(c(36, 1044), c(358, 358))
line_at(c(542, 542), c(36, 330))
text_at(36, 317, "Sukuk in the monthly records", 23, bold = TRUE)
text_at(36, 285, "Distinct security codes at each reporting date", 16, muted)
x <- seq(94, 498, length.out = length(monthly))
scale_y <- function(n) 71 + (n - 350) * 1.50
for (tick in seq(350, 450, by = 25)) {
  line_at(c(88, 502), rep(scale_y(tick), 2))
  text_at(71, scale_y(tick), tick, 14, muted, "right")
}
y <- scale_y(monthly)
line_at(x, y, teal, 4)
ends <- c(1, length(x))
grid.circle(x[ends], y[ends], r = unit(5, "native"), default.units = "native",
            gp = gpar(col = teal, fill = teal))
text_at(x[ends], y[ends] + 21, monthly[ends], 16, teal, "centre", TRUE)
ticks <- c(1, 7, 13, 19, 24)
text_at(x[ticks], 40, c("Jan 23", "Jul 23", "Jan 24", "Jul 24", "Dec 24"),
        14, muted, "centre")

text_at(577, 317, "SBSN allocations by sector", 23, bold = TRUE)
text_at(577, 285, paste(sum(sectors), "project records across eight sectors"), 16, muted)
for (i in seq_along(sectors)) {
  ypos <- 247 - (i - 1) * 29
  text_at(577, ypos, names(sectors)[i], 15)
  grid.rect(772, ypos, width = 210 * as.numeric(sectors[i]) / max(sectors), height = 13,
            just = c("left", "centre"), default.units = "native",
            gp = gpar(fill = blue, col = NA))
  text_at(1044, ypos, as.integer(sectors[i]), 15, ink, "right", TRUE)
}
popViewport()
invisible(dev.off())
