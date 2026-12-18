# Run from the project root after the first launch has prepared the boundaries.
suppressPackageStartupMessages(source("global.R"))
totals <- sbsn_allocation %>%
  group_by(Province) %>%
  summarise(amount = sum(Total_Value) / 1e12, .groups = "drop")
regions <- left_join(indonesia_simple, totals, by = "Province")
stopifnot(!anyNA(regions$amount), nrow(regions) == 34L)
bangka <- filter(regions, Province == "Bangka Belitung")
ink <- "#112F44"
water <- "#EAF4F8"

figure <- ggplot(regions) +
  geom_sf(aes(fill = amount), colour = "#41657A", linewidth = 0.23) +
  geom_sf(data = bangka, fill = NA, colour = ink, linewidth = 0.5) +
  annotate("segment", x = 106.1, y = -2.25, xend = 108.8, yend = 5.05,
           colour = ink, linewidth = 0.4) +
  annotate("point", x = 106.1, y = -2.25, colour = ink, size = 2.4) +
  annotate("text", x = 109.05, y = 5.55, label = "Bangka Belitung",
           colour = ink, fontface = "bold", hjust = 0, size = 4.4) +
  annotate("text", x = 109.05, y = 4.5, hjust = 0, colour = ink, size = 4,
           label = sprintf("IDR %.1f billion", bangka$amount * 1000)) +
  scale_fill_gradientn(colours = c("#FFF7C5", "#7BD2BD", "#24979F", "#22699A", "#132F62"),
                       limits = c(0, max(regions$amount)), breaks = 0:4,
                       name = "Allocation (IDR trillion)") +
  guides(fill = guide_colourbar(barwidth = 23, barheight = 0.7)) +
  labs(title = "SBSN project allocations by province",
       subtitle = "Indonesia    /    2023–2024    /    All sectors",
       caption = "Sources: SBSN allocation records and GADM 4.1 boundaries") +
  coord_sf(datum = NA, xlim = c(94, 142), ylim = c(-11.5, 6.7), expand = FALSE) +
  theme_void(base_size = 14) +
  theme(plot.background = element_rect(fill = "white", colour = NA),
        panel.background = element_rect(fill = water, colour = NA),
        plot.margin = margin(20, 24, 15, 24),
        plot.title = element_text(colour = ink, face = "bold", size = 21),
        plot.subtitle = element_text(colour = "#067566", margin = margin(5, 0, 12, 0)),
        plot.caption = element_text(colour = "#456173", size = 10),
        legend.position = "bottom", legend.margin = margin(12, 0, 5, 0))
ggsave("docs/provincial-allocations.png", figure, device = ragg::agg_png,
       width = 12, height = 6.65, dpi = 150)
