SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[fact_purchase_orders](
	[Date] [date] NULL,
	[Material_ID] [varchar](8000) NULL,
	[Plant_ID] [varchar](8000) NULL,
	[Vendor] [varchar](8000) NULL,
	[PurchaseOrderQty] [float] NULL,
	[GoodsIssueQty] [float] NULL,
	[GoodsReceiptQty] [float] NULL
) ON [PRIMARY]
GO
CREATE CLUSTERED COLUMNSTORE INDEX [ClusteredIndex] ON [dbo].[fact_purchase_orders] WITH (DROP_EXISTING = OFF, COMPRESSION_DELAY = 0) ON [PRIMARY]
GO
