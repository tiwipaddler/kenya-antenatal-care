save_figure <- function(adjusted, path, practice) {
  shown <- characteristics[c("education", "wealth", "home")]
  data <- adjusted |>
    filter(characteristic %in% shown) |>
    mutate(
      characteristic = factor(characteristic, shown),
      group = factor(group, rev(unique(group)))
    )
  figure <- ggplot(data, aes(adjusted_percent, group)) +
    geom_linerange(aes(xmin = low, xmax = high), colour = "#8fb8b3", linewidth = 1.6) +
    geom_point(colour = "#0b6157", size = 3) +
    geom_text(aes(label = sprintf("%.0f%%", adjusted_percent)), vjust = -1, size = 3.4) +
    facet_grid(rows = vars(characteristic), scales = "free_y", space = "free_y", switch = "y") +
    scale_x_continuous(labels = \(x) paste0(x, "%"), limits = c(0, NA)) +
    labs(
      title = "Women with fewer than four antenatal visits",
      subtitle = paste(
        "Adjusted for the other characteristics.",
        "Bars show 95% confidence intervals."
      ),
      caption = if (practice) "INVENTED PRACTICE DATA. NOT A RESULT." else "Kenya Mini DHS 2025-26",
      x = NULL, y = NULL
    ) +
    theme_minimal(base_size = 12) +
    theme(
      panel.grid.major.y = element_blank(),
      panel.grid.minor = element_blank(),
      plot.title = element_text(face = "bold"),
      plot.title.position = "plot",
      strip.placement = "outside",
      strip.text.y.left = element_text(angle = 0, face = "bold", hjust = 1)
    )
  ggsave(path, figure, width = 8, height = 5.5, dpi = 150, bg = "white")
}
