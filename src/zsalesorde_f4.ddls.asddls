@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds For Sales order f4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSALESORDE_F4 as select distinct from I_SalesOrder as a

{
  key  '01' as  YY1_OrderType_SDH,
  'B-Second'  as OrderName
}

union select distinct from I_SalesOrder as a

{
  key  '02' as  YY1_OrderType_SDH,
     'Surplus'  as OrderName
}
