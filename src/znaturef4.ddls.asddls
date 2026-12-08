@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZNATURE_F4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZNATUREF4 as select from znature_tmg_tab
{
    key nature_name
}
