@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSAL_CON_F4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSAL_CON_F4 as select from I_SalesDocumentItem as a 
left outer join I_SalesDocument as k on a.SalesDocument = k.SalesDocument
left outer join I_SalesDocumentPartner as b on a.SalesDocument = b.SalesDocument and b.PartnerFunction = 'WE'
left outer join I_Customer as c on a.SoldToParty = c.Customer 

{
    key a.SalesDocument,
    key a.SalesDocumentItem,
    key a.Material,
        k.YY1_BuyerName_SDH as BUYER_NAME,
        k.CreationDate,
        a.SoldToParty,
        c.CustomerName as soldtopartyname,
        b.Customer as shiptoparty,
        k.CreationTime
}
where a.SalesDocumentType = 'KM' and ( k.SalesDocApprovalStatus <> 'A' ) // and k.SalesDocApprovalStatus <> 'A' )
and a.SDProcessStatus <> 'C'
group  by 

        a.SalesDocument,
        a.Material,
        a.SalesDocumentItem,
        a.SoldToParty,
        k.CreationDate,
         c.CustomerName,
        k.YY1_BuyerName_SDH,
        b.Customer,
        k.CreationTime
