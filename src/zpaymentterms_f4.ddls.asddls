@AbapCatalog.sqlViewName: 'YPAYMENTTEMSR'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds For Sales Order'
@Metadata.ignorePropagatedAnnotations: true
define view ZPAYMENTTERMS_F4 as select from I_PaymentTermsText as a 
{
    key a.PaymentTerms,
        a.PaymentTermsName 
} 
where 
a.Language = 'E'

