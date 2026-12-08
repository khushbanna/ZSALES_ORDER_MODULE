@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZREMAIN_QTY'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZREMAIN_QTY as select from I_SalesDocumentItem
{
    key YY1_ReferenceSalesCont_SDI,
        sum(cast(RequestedQuantityInBaseUnit as abap.dec( 15, 3) ) ) as order_qty
}


group by 
YY1_ReferenceSalesCont_SDI
