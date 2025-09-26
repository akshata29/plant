# Plant Manufacturing Lakehouse — Data Source Instructions

## General knowledge
• **Purpose**: Single integrated source for all plant manufacturing, inventory, procurement, and production planning analytics. Use this source for all operational reporting and KPI calculations.
• **Native language**: SQL only - this is a Microsoft Fabric Lakehouse with delta tables optimized for analytical queries.
• **Default date column**: `Date` (appears in all fact tables); **Default grain**: Daily; **Default filter**: Last 2 years (2023-08-29 to current date).
• **Cross-filtering**: Fully supported within this source via shared dimension keys (Date, Material_ID, Plant_ID).
• **RLS/CLS**: No row-level security implemented; all operational data is accessible. No sensitive PII fields present.

## Table descriptions

### Dimension Tables
• **dim_date**: Time dimension table with Date (PK), Year, Month, Day, Week, IsWeekend flag. Join to all fact tables via Date column for time-based filtering and grouping.
• **dim_material**: Material master with Material_ID (PK), MaterialDescription, MaterialType (ZRAW/ZINT/ZFIN). Join to fact tables via Material_ID for material-based analysis and hierarchy reporting.
• **dim_plant**: Plant/location master with Plant_ID (PK), PlantDescription. Covers manufacturing plants (M###) and distribution centers (D###). Join to fact tables via Plant_ID.

### Fact Tables  
• **fact_inventory**: Daily inventory snapshots with Date, Material_ID, Plant_ID (composite key). Measures: UnrestrictedStockQty/Gallons, InTransitQty/Gallons, BlockedQty/Gallons. Join to all dimensions.
• **fact_production_plan**: Production planning data with Date, Material_ID, Plant_ID, MaterialType. Measure: PlannedProductionQty. Links to dim_material and dim_plant.
• **fact_purchase_orders**: Procurement transactions with Date, Material_ID, Plant_ID, Vendor. Measures: PurchaseOrderQty, GoodsIssueQty, GoodsReceiptQty. Contains vendor performance data.
• **fact_safety_stock**: Static safety stock parameters with Plant_ID, Material_ID, Vendor (composite key). Measures: SafetyStockQuantity, HeelStock, LeadTime (days). No date dimension.

## When asked about…
• **Current inventory levels** → Query fact_inventory with MAX(Date) filter, use UnrestrictedStockQty/Gallons
• **Inventory by material type** → Join fact_inventory → dim_material, group by MaterialType (ZRAW/ZINT/ZFIN)
• **Plant utilization** → Join fact_production_plan → dim_plant, filter by Plant_ID starting with 'M' (manufacturing)
• **Distribution center stock** → Join fact_inventory → dim_plant, filter by Plant_ID starting with 'D' (distribution)
• **Material availability** → Sum UnrestrictedStockQty + InTransitQty from fact_inventory, exclude BlockedQty
• **Vendor performance** → Join fact_purchase_orders → fact_safety_stock on Material_ID+Plant_ID+Vendor, compare actual vs planned delivery
• **Safety stock violations** → Join fact_inventory → fact_safety_stock, where UnrestrictedStockQty < SafetyStockQuantity
• **Production vs plan variance** → Compare fact_production_plan.PlannedProductionQty with actual production (requires external source)
• **Lead time analysis** → Use fact_safety_stock.LeadTime with fact_purchase_orders delivery dates
• **Weekend impact** → Join any fact table → dim_date, filter by IsWeekend = 1 vs 0
• **Monthly trends** → Join fact tables → dim_date, group by Year, Month for time series
• **Raw material pipeline** → Filter dim_material.MaterialType = 'ZRAW', join to fact_inventory and fact_purchase_orders
• **Finished goods analysis** → Filter dim_material.MaterialType = 'ZFIN', typically at distribution centers (Plant_ID like 'D%')
• **Cross-plant transfers** → Look for same Material_ID with InTransitQty > 0 across different Plant_IDs in fact_inventory
• **Blocked stock issues** → Query fact_inventory where BlockedQty > 0, join to dim_material for root cause analysis
• **Heel stock management** → Use fact_safety_stock.HeelStock for tank bottom/residual calculations
• **Daily snapshots** → All fact tables except fact_safety_stock have daily grain via Date column
• **Vendor consolidation** → Group fact_purchase_orders and fact_safety_stock by Vendor for supplier analysis
• **Material flow analysis** → Trace ZRAW → ZINT → ZFIN progression through production cycle
• **Plant efficiency** → Compare planned vs actual across manufacturing plants (M### codes)

## Calculations & measures

**Available Inventory** = `SUM(UnrestrictedStockQty)` - Excludes blocked and in-transit stock
**Total Stock** = `SUM(UnrestrictedStockQty + InTransitQty + BlockedQty)` - All stock regardless of status  
**Safety Stock Coverage** = `UnrestrictedStockQty / SafetyStockQuantity` - Values < 1.0 indicate shortage risk
**Inventory Turnover** = `SUM(GoodsIssueQty) / AVG(UnrestrictedStockQty)` - Requires time period aggregation
**Fill Rate** = `SUM(GoodsReceiptQty) / SUM(PurchaseOrderQty)` - Vendor delivery performance
**Lead Time Variance** = `DATEDIFF(GoodsReceiptDate, PurchaseOrderDate) - LeadTime` - Delivery timing analysis
**Volume Conversion** = Use Gallons measures for liquid materials, Qty measures for discrete items

**Filter caveats**: 
- Exclude test plants (none identified in current data)
- Safety stock calculations only valid where fact_safety_stock records exist
- Production variance requires external actual production data

## Constraints & pitfalls
• **Non-additive measures**: Safety stock quantities and lead times cannot be summed across materials/plants
• **Null semantics**: All quantity measures can be NULL - treat as zero for aggregations using ISNULL() or COALESCE()
• **Late-arriving facts**: Inventory data may arrive 1-2 days after actual date - use latest available data for current state
• **Slowly changing dimensions**: Material and plant descriptions may change over time but no history tracking implemented
• **Date boundaries**: fact_inventory (2024-08-29 to 2025-08-29), fact_production_plan (2025-08-29 to 2026-08-29), fact_purchase_orders (2025-01-01 to 2025-12-31)
• **Dual units**: Always specify whether using Qty (units/pieces) or Gallons (volume) measures - both available in inventory facts
• **Vendor codes**: Format V#### - vendor dimension not implemented, vendor appears only as attribute in fact tables
• **Material hierarchy**: ZRAW (raw) feeds ZINT (intermediate) feeds ZFIN (finished) - no explicit parent-child relationships in schema
• **Plant types**: Manufacturing (M###) vs Distribution (D###) determined by Plant_ID prefix only
• **Safety stock grain**: Static data without date dimension - represents current policies, not historical
• **Time zone**: All dates in UTC - no local plant timezone conversion available