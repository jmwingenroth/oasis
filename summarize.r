library(jsonlite)
library(data.table)

# Get CA node list from CAISO price map API
map_data <- fromJSON(
  "https://wwwmobile.caiso.com/Web.Service.Chart/api/v3/ChartService/PriceContourMap1"
)
nodes <- rbindlist(Filter(nrow, map_data$l$m))
ca_coords <- nodes[a == "CA", .(
  NODE_ID = n,
  lat = sapply(c, `[`, 1),
  lon = sapply(c, `[`, 2)
)]
ca_nodes <- ca_coords$NODE_ID
cat("CA nodes on map:", length(ca_nodes), "\n")

# Accumulate sum and count per node to avoid holding all data in memory
files <- list.files("extracted", pattern = "\\.csv$", full.names = TRUE)
cat("Reading", length(files), "files...\n")

parts <- vector("list", length(files))
for (i in seq_along(files)) {
  dt <- fread(files[i], select = c("NODE_ID", "MW"))
  dt <- dt[NODE_ID %in% ca_nodes]
  parts[[i]] <- dt[, .(sum_mw = sum(MW), n = .N), by = NODE_ID]
  cat(i, "/", length(files), "-", basename(files[i]),
      "| CA rows:", parts[[i]][, sum(n)], "\n")
}

all_parts <- rbindlist(parts)
summary_dt <- all_parts[, .(avg_lmp = sum(sum_mw) / sum(n),
                             n_intervals = sum(n)), by = NODE_ID]
summary_dt <- ca_coords[summary_dt, on = "NODE_ID"]
setorder(summary_dt, NODE_ID)

dir.create("summary", showWarnings = FALSE)
fwrite(summary_dt, "summary/avg_lmp_by_node.csv")
cat("Saved summary/avg_lmp_by_node.csv with", nrow(summary_dt), "nodes\n")
