@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZMATERIAL F4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZMATERIAL_F4 as select from I_Product as a 
left outer join I_ProductPlantBasic as b on a.Product = b.Product
left outer join I_ProductDescription as c on a.Product = c.Product and c.Language = 'E'
{
    
   key a.Product,
   key b.Plant,
       a.Division,
       a.BaseUnit as uom,
       c.ProductDescription,
       a.YY1_GSM_PRD,
       a.YY1_WidthCM_PRD
       
}

//where ( a.ProductType = 'ZFFR' or a.ProductType = 'ZFFP' or a.ProductType = 'ZFFD' )
