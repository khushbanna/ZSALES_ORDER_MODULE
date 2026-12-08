@AbapCatalog.sqlViewName: 'ZCOLORR'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZCOLOR_F4'
@Metadata.ignorePropagatedAnnotations: true
define view ZCOLOR_F4 as select from zcolor_mas_tmg
{
    key color
}
