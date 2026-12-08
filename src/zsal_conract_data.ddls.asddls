@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSAL_CONRACT_DATA'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSAL_CONRACT_DATA as select from I_SalesDocument as a 
left outer join I_SalesDocumentItem as c on a.SalesDocument = c.SalesDocument
left outer join ZREMAIN_QTY as p on p.YY1_ReferenceSalesCont_SDI = a.SalesDocument
left outer join I_SalesDocumentPartner as b on a.SalesDocument = b.SalesDocument and b.PartnerFunction = 'ZE'
left outer join I_SalesDocumentPartner as HOD on HOD.SalesDocument = a.SalesDocument and HOD.PartnerFunction = 'ZH'
left outer join I_CustomerSalesArea as m on a.SoldToParty = m.Customer
left outer join ZEXCH_CURR as k on m.Currency = k.SourceCurrency 
left outer join I_ExchangeRateRawData as s on s.SourceCurrency = k.SourceCurrency and s.ValidityStartDate = k.ValidityStartDate
left outer join ZPAYMENTTERMS_F4 as t on ( t.PaymentTerms = a.CustomerPaymentTerms )
left outer join ZSUS_F4 as tt on ( tt.suffix = a.YY1_Sustainablity_SDH )
{

    key a.SalesDocument,
    key c.SalesDocumentItem,
    key c.Material as grey_material,
        a.SoldToParty,
        b.Supplier as marketing_person,
        HOD.Supplier as Marketing_HOD,
        a.PurchaseOrderByCustomer as Cust_Reference,
        a.CustomerPurchaseOrderDate as Cust_Reference_date,
        a.YY1_BuyerName_SDH as buyername,
        a.YY1_NominatedNonNomina_SDH,
        a.YY1_Sustainablity_SDH,
        tt.sus_type ,
        a.YY1_Traceability_SDH,
        m.Currency as Doc_Currency,
    
        case when  m.Currency = 'INR' then cast( '1.00' as abap.dec( 10, 3 ) )
        else  s.ExchangeRate end as currency_value,
        a.IncotermsClassification as Incoterms,
        a.IncotermsLocation1 as Incoterms_1,
        a.CustomerPaymentTerms as Terms_Payment,
        t.PaymentTermsName,
        c.RequestedQuantityUnit as uom,
        c.YY1_DyedRate_SDI as Dyed_rate,
        c.YY1_PrintRate_SDI as Print_rate,
        c.YY1_WhiteRate_SDI as White_rate,
        c.YY1_RFDRate_SDI as Rfd_rate,
        coalesce( cast(c.RequestedQuantityInBaseUnit as abap.dec( 15, 3) ) + cast(( c.RequestedQuantityInBaseUnit * c.OverdelivTolrtdLmtRatioInPct ) / 100 as abap.dec( 15, 3) )
        ,0 ) - coalesce (p.order_qty,0 ) as remain_qty

}

where c.SDProcessStatus <> 'C'
