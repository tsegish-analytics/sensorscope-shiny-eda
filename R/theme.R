# Shared ggplot theme. Body text stays dark on a light panel.

theme_sensorscope <- function(base_size = 12) {
  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", colour = "#1b2430"),
      plot.subtitle = ggplot2::element_text(colour = "#3d4c5c"),
      axis.title = ggplot2::element_text(colour = "#1b2430"),
      axis.text = ggplot2::element_text(colour = "#1b2430"),
      strip.text = ggplot2::element_text(face = "bold", colour = "#1b2430"),
      legend.title = ggplot2::element_text(colour = "#1b2430"),
      legend.text = ggplot2::element_text(colour = "#1b2430"),
      panel.grid.minor = ggplot2::element_blank()
    )
}
