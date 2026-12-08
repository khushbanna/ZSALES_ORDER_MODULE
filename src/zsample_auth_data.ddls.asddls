@AbapCatalog.sqlViewName: 'YSALESSAMPLE'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds For Sales Order Module Pool'
@Metadata.ignorePropagatedAnnotations: true
define view ZSAMPLE_AUTH_DATA as select from zprod_user_id_va
{
    key userid as Userid,
    key tcode as Tcode
} 
where tcode = 'SO-01'
