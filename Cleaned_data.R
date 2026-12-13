library(dplyr)
library(readr)

# 1. Automatically find the folder where your NASA CSVs are saved
if (!any(grepl("GLDAS_CLSM025", list.files()))) {
  if (dir.exists("C:/Users/HP/Downloads")) {
    setwd("C:/Users/HP/Downloads")
  }
}

# 2. Auto-detect the exact filenames for each variable
rain_file  <- list.files(pattern = "Rainf_f_tavg.*19600101.*\\.csv$")[1]
tair_file  <- list.files(pattern = "Tair_f_tavg.*19600101.*\\.csv$")[1]
wind_file  <- list.files(pattern = "Wind_f_tavg.*19600101.*\\.csv$")[1]
solar_file <- list.files(pattern = "SWdown_f_tavg.*19600101.*\\.csv$")[1]

# 3. Read all 4 CSVs (skipping the 8 NASA metadata header rows)
rain  <- read_csv(rain_file,  skip = 8, show_col_types = FALSE)
tair  <- read_csv(tair_file,  skip = 8, show_col_types = FALSE)
wind  <- read_csv(wind_file,  skip = 8, show_col_types = FALSE)
solar <- read_csv(solar_file, skip = 8, show_col_types = FALSE)

# 4. Rename columns cleanly
colnames(rain)  <- c("Date", "Rain_raw")
colnames(tair)  <- c("Date", "Temp_K")
colnames(wind)  <- c("Date", "Wind_ms")
colnames(solar) <- c("Date", "Solar_Wm2")

# 5. Merge, convert units, and add seasonal/era columns
vietnam_clean <- rain %>%
  inner_join(tair,  by = "Date") %>%
  inner_join(wind,  by = "Date") %>%
  inner_join(solar, by = "Date") %>%
  filter(Rain_raw != -9999, Temp_K != -9999, Wind_ms != -9999, Solar_Wm2 != -9999) %>%
  mutate(
    Date      = as.Date(trimws(Date)),
    Year      = as.integer(format(Date, "%Y")),
    Month     = as.integer(format(Date, "%m")),
    Precip_mm = Rain_raw * 86400,     # kg/m^2/s -> mm/day
    Temp_C    = Temp_K - 273.15,      # Kelvin -> Celsius
    Season    = ifelse(Month %in% 9:12, "Typhoon / Wet (Sep-Dec)", "Drier Season (Jan-Aug)"),
    Era       = ifelse(Year < 1988, "1960-1987 (Early)", "1988-2014 (Recent)")
  ) %>%
  select(Date, Year, Month, Season, Era, Precip_mm, Temp_C, Wind_ms, Solar_Wm2)

# 6. Verify and save clean dataset
stopifnot(nrow(vietnam_clean) >= 18250)
write_csv(vietnam_clean, "central_vietnam_climate_1960_2014.csv")
cat("Success! Saved central_vietnam_climate_1960_2014.csv with", nrow(vietnam_clean), "rows in:", getwd(), "\n")