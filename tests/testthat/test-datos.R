test_that("gestantes tiene la estructura documentada", {
  expect_equal(dim(gestantes), c(300L, 9L))
  expect_equal(levels(gestantes$grupo), c("Control", "Intervenci\u00f3n"))
  expect_equal(levels(gestantes$anemia), c("No", "S\u00ed"))
  expect_equal(sum(is.na(gestantes$nivel_educativo)), 8L)
  expect_equal(sum(is.na(gestantes$edad_gestacional)), 5L)
  expect_equal(attr(gestantes$hemoglobina, "label"), "Hemoglobina")
})
