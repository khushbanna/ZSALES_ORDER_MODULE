@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZORDERTYPE_F4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZORDERTYPE_F4 as select from I_SalesOrderType
{
   key SalesOrderType 
}
