@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Finish Material'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZFINISH_MAT_NEW as select from I_SalesDocumentItem as a 
left outer join I_Product as b on a.Material = b.Product 
left outer join ZOLD_MAT as C on C.ProductOldID = b.ProductOldID
left outer join I_Product as M on C.Product = M.Product 
left outer join I_ProductDescription as k on C.Product = k.Product and k.Language = 'E'



{
   key a.SalesDocument,
   key a.SalesDocumentItem,
   key a.Plant   ,
      key C.Product as fin_mat,
       C.ProductType,
       a.Material as grey_mat,
       C.Division as Division,
       C.ProductDistributionChnl as DistributionChannel,
       M.YY1_WidthCM_PRD as width, 
       k.ProductDescription as fin_mat_des,
       C.type,
       0 as quantity,
       a.RequestedQuantityUnit as uom,
       a.SDProcessStatus as overall_status,
       M.YY1_GSM_PRD as GSM
}



//group by 
//   a.SalesDocument,
//   a.SalesDocumentItem,
//   a.rate,
//   a.type,   
//   c.Product
