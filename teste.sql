SELECT [timestamp]
      ,AD.[Document No_]
      ,AD.[Source Type]
      ,AD.[Source No_]
      ,AD.[Description]
      ,AD.[Comment]
      ,AD.[Document Link]
      ,AD.[Reserved]
      ,AD.[Deleted]
      ,AD.[Date Created]
      ,AD.[Time Created]
      ,AD.[User Created]
      ,AD.[Last Date Updated]
      ,AD.[Last Time Updated]
      ,AD.[Last User Updated]
  FROM [SRVDYNAMICS-SN].[Bolaffi_R2].[dbo].[Bolaffi Spa$ASC Document] AD
  where [Document No_] like '%13194%'
 
GO
SELECT PH.[Document Type]
      ,DL.[Entity Code]
      ,PH.[Buy-from Vendor No_]
      ,PH.[Pay-to Name]
      ,PH.[Posting Date]
      ,PH.[Document Date]
      ,DL.[Document No_]
      ,AD.[Description]
      ,AD.[Document Link]
FROM [Bolaffi_R2_Copia].[dbo].[Bolaffi Spa$Purchase Header]  PH
LEFT JOIN [Bolaffi_R2_Copia].[dbo].[Bolaffi Spa$ASC Document Link]  DL ON PH.[No_] = DL.[Entity Code]
LEFT JOIN [Bolaffi_R2_Copia].[dbo].[Bolaffi Spa$ASC Document]  AD ON DL.[Document No_] = AD.[Document No_]
WHERE PH.[Buy-from Vendor No_] = '501803'
-- WHERE DL.[Entity Code] = 'OA26_01466'
-- WHERE AD.[Document No_] = 'FILE013194'




DROP TABLE IF EXISTS  [dbo].[Bolaffi Spa$Purchase Header]
SELECT     *
INTO          [Bolaffi Spa$Purchase Header]
FROM        [SRVDYNAMICS-SN].[Bolaffi_R2].[dbo].[Bolaffi Spa$Purchase Header] WITH (NOLOCK)


DROP TABLE IF EXISTS  [dbo].[Bolaffi Spa$ASC Document Link]
SELECT     *
INTO          [Bolaffi Spa$ASC Document Link]
FROM        [SRVDYNAMICS-SN].[Bolaffi_R2].[dbo].[Bolaffi Spa$ASC Document Link] WITH (NOLOCK)


DROP TABLE IF EXISTS  [dbo].[Bolaffi Spa$ASC Document]
SELECT     *
INTO          [Bolaffi Spa$ASC Document]
FROM        [SRVDYNAMICS-SN].[Bolaffi_R2].[dbo].[Bolaffi Spa$ASC Document] WITH (NOLOCK)

