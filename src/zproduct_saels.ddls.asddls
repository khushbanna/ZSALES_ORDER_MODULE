@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZPRODUCT_SAELS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZPRODUCT_SAELS as select from I_ProductSalesDelivery 
{
    key Product,
        ProductDistributionChnl,
        FirstSalesSpecProductGroup
}

//where FirstSalesSpecProductGroup <> ''

group by 
        Product,
        ProductDistributionChnl,
        FirstSalesSpecProductGroup
