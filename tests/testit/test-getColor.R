assert("getColor() maps palette indices and keeps color names", {
  pal <- palette()
  (getColor("black") %==% "black")
  (getColor(c("red", "black")) %==% c("red", "black"))
  (getColor(2) %==% pal[2])
  (getColor(1:8) %==% pal[1:8])
  (getColor(c(1, "red", 4)) %==% c(pal[1], "red", pal[4]))
  # indices beyond the palette length wrap around it
  (getColor(c("40", 5, "blue")) %==%
    c(pal[(40 - 1) %% length(pal) + 1], pal[5], "blue"))
})
