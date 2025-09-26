SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[fact_inventory](
	[Date] [date] NULL,
	[Material_ID] [varchar](8000) NULL,
	[Plant_ID] [varchar](8000) NULL,
	[UnrestrictedStockQty] [float] NULL,
	[UnrestrictedStockGallons] [float] NULL,
	[InTransitQty] [float] NULL,
	[InTransitGallons] [float] NULL,
	[BlockedQty] [float] NULL,
	[BlockedGallons] [float] NULL
) ON [PRIMARY]
GO
CREATE CLUSTERED COLUMNSTORE INDEX [ClusteredIndex] ON [dbo].[fact_inventory] WITH (DROP_EXISTING = OFF, COMPRESSION_DELAY = 0) ON [PRIMARY]
GO
