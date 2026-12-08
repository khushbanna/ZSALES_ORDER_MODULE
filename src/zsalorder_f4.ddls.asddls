@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSALORDER_F4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSALORDER_F4 as select from I_SalesDocumentItem as a
left outer join I_Customer   as b on ( b.Customer = a.SoldToParty )
{
    key a.SalesDocument,
     a.Material,
     a.CreationDate,
     a.SoldToParty,
     b.CustomerName,
     a.CreationTime
}
where
( a.SalesDocumentType = 'TA' or a.SalesDocumentType = 'CBRE' or a.SalesDocumentType = 'G2' 
 or a.SalesDocumentType = 'L2' )

group by a.SalesDocument ,
     a.Material,
     a.CreationDate,
     a.SoldToParty,
     b.CustomerName,
     a.CreationTime


    
