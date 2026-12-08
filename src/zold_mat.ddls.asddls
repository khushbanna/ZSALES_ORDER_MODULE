@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZOLD_MAT'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZOLD_MAT as select from I_Product as a 
left outer join ZPRODUCT_SAELS as b on a.Product = b.Product

{
    key a.Product,
        a.Division,
        b.ProductDistributionChnl,
        b.FirstSalesSpecProductGroup as type,
        a.ProductOldID,
        a.ProductType 
}

where  
 ( a.ProductType = 'ZFFP' or a.ProductType = 'ZFFD' or a.ProductType = 'ZFFR'
or a.ProductType = 'ZYPR' or a.ProductType = 'ZGFO'  )
