@AbapCatalog.sqlViewName: 'YHODF4MARKTING'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds For Sales Order Program'
@Metadata.ignorePropagatedAnnotations: true
define view ZMARKETING_HOD_F4 as select distinct from 
 I_Supplier as a
{
  key  a.Supplier,
       a.SupplierName,
       a.AddressSearchTerm1
       
}

where a.SupplierAccountGroup = 'ZEMP'
and a.AddressSearchTerm2 = 'HOD'
