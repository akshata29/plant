SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[fact_production_plan](
	[Date] [date] NULL,
	[Material_ID] [varchar](8000) NULL,
	[Plant_ID] [varchar](8000) NULL,
	[MaterialType] [varchar](8000) NULL,
	[PlannedProductionQty] [float] NULL
) ON [PRIMARY]
GO
CREATE CLUSTERED COLUMNSTORE INDEX [ClusteredIndex] ON [dbo].[fact_production_plan] WITH (DROP_EXISTING = OFF, COMPRESSION_DELAY = 0) ON [PRIMARY]
GO
