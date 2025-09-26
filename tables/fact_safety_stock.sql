SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[fact_safety_stock](
	[Plant_ID] [varchar](8000) NULL,
	[Material_ID] [varchar](8000) NULL,
	[Vendor] [varchar](8000) NULL,
	[LeadTime] [int] NULL,
	[SafetyStockQuantity] [float] NULL,
	[HeelStock] [float] NULL
) ON [PRIMARY]
GO
CREATE CLUSTERED COLUMNSTORE INDEX [ClusteredIndex] ON [dbo].[fact_safety_stock] WITH (DROP_EXISTING = OFF, COMPRESSION_DELAY = 0) ON [PRIMARY]
GO
