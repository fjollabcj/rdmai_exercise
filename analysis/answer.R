# Q2 cleaning stage. `amount` is in cents according to codebook.md.
users <- read.csv("data/raw/users.csv", stringsAsFactors = FALSE,
                  na.strings = c("", "NA"))
rentals <- read.csv("data/raw/rentals.csv", stringsAsFactors = FALSE,
                    na.strings = c("", "NA"))

# Keep one record per rental and one row per user before matching renter types.
stopifnot(!anyDuplicated(rentals$rental_id))
stopifnot(!anyDuplicated(users$user_id))
cat("Rows at start (all rentals):", nrow(rentals), "\n")

# Match by renter ID so deleted listings do not remove completed rentals.
rentals$renter_type <- users$type[match(rentals$renter_id, users$user_id)]
rentals$renter_id_unmatched <- is.na(match(rentals$renter_id, users$user_id))

# Q2 includes completed rentals only; no-shows are charged but are not completed.
completed <- rentals[rentals$status == "completed", ]
cat("Rows after completed-status filter:", nrow(completed), "\n")
cat("Rows excluded by completed-status filter:",
    nrow(rentals) - nrow(completed), "\n")
cat("Completed rentals with renter_id unmatched to users$user_id:",
    sum(completed$renter_id_unmatched), "\n")

# Missing renter type is not a comparison group. Report this exclusion explicitly.
missing_type <- is.na(completed$renter_type) |
  !nzchar(trimws(completed$renter_type))
cat("Completed rentals excluded because renter type is missing:",
    sum(missing_type), "\n")

# Keep only the two requested renter groups.
q2_clean <- completed[
  !missing_type & completed$renter_type %in% c("student", "professional"),
]
cat("Rows after renter-type filter:", nrow(q2_clean), "\n")
cat("Rows excluded by renter-type filter:",
    nrow(completed) - nrow(q2_clean), "\n")

# The codebook specifies cents; express each rental amount in euros.
q2_clean$amount_eur <- q2_clean$amount / 100

# Calculate the average amount per completed rental for each renter group.
professional_mean <- mean(
  q2_clean$amount_eur[q2_clean$renter_type == "professional"]
)
student_mean <- mean(q2_clean$amount_eur[q2_clean$renter_type == "student"])

cat("Professional rentals:",
    sum(q2_clean$renter_type == "professional"),
    "| average euros:", sprintf("%.3f", professional_mean), "\n")
cat("Student rentals:",
    sum(q2_clean$renter_type == "student"),
    "| average euros:", sprintf("%.3f", student_mean), "\n")

# The checker expects the Q2 keys and values rounded to one decimal place.
answer <- data.frame(
  key = c("question", "professional", "student", "produced_by"),
  value = c("Q2", sprintf("%.1f", professional_mean),
            sprintf("%.1f", student_mean), "analysis/answer.R")
)
write.csv(answer, "outputs/answer.csv", row.names = FALSE, quote = FALSE)
