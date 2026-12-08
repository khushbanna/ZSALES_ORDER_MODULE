@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'zitem_text'
@Metadata.ignorePropagatedAnnotations: true
define view entity zitem_text as select from I_SalesDocumentItem
{
    key SalesDocument,
    key SalesDocumentItem,
    
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZGET_ITEM_TEXT'
      cast( '  ' as abap.char( 1000 ) ) as remark ,
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZGET_ITEM_TEXT'
      cast( '  ' as abap.char( 4 ) ) as longtextid 
    
}
