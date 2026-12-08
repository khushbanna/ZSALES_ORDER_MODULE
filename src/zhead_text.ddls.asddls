@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'zhead_text'
@Metadata.ignorePropagatedAnnotations: true
define view entity zhead_text as select from I_SalesDocument
{
    key SalesDocument,
    
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZGET_HEAD_TEXT'
      cast( '  ' as abap.char( 1000 ) ) as remark1,
      
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZGET_HEAD_TEXT'
      cast( '  ' as abap.char( 1000 ) ) as remark2
      
      
}
