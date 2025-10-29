library(DBI)
library(RMySQL)
library(RSQLite)

con_mysql <- dbConnect(
  RMySQL::MySQL(),
  dbname   = "tpch",
  host     = "127.0.0.1",
  port     = 3306,
  user     = "root",
  password = "TMS@3456ErTY"
)

query<-"
Select
    ps.ps_partkey       AS ps_partkey,
    ps.ps_suppkey       AS ps_suppkey,
    ps.ps_availqty      AS ps_availqty,
    YEAR(l.l_shipdate)  AS year,
    SUM(l.l_quantity)   AS shippedQuantity
From partsupp ps
Join lineitem l
    On ps.ps_partkey = l.l_partkey
   And  ps.ps_suppkey = l.l_suppkey
Group by
    ps.ps_partkey,
    ps.ps_suppkey,
    ps.ps_availqty,
    YEAR(l.l_shipdate)
Order by
    ps.ps_partkey,
    ps.ps_suppkey,
    YEAR(l.l_shipdate)
"

summary_df <- dbGetQuery(con_mysql, query)
conn_sqlite <- dbConnect(RSQLite::SQLite(), "inventory_analysis.sqlite")
dbWriteTable(conn_sqlite, "summary_table", summary_df, overwrite = TRUE)

query_overstock <- "
Select
    ps_partkey,
    ps_suppkey,
    ps_availqty,
    year,
    shippedQuantity,
    100.0 * (CAST(ps_availqty AS REAL) / CAST(shippedQuantity AS REAL)) AS percentageOverstocked
From summary_table
Where year = 2018
  And shippedQuantity >= 6
Order by percentageOverstocked DESC
Limit 10;
"

overstock_df <- dbGetQuery(conn_sqlite, query_overstock)
print(overstock_df)

dbDisconnect(con_mysql)
dbDisconnect(conn_sqlite)

