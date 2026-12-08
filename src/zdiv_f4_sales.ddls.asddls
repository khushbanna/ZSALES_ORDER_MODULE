@AbapCatalog.sqlViewName: 'YDIVSIOF4'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds For Division f4'
@Metadata.ignorePropagatedAnnotations: true
define view ZDIV_F4_sales as select from I_Division as a 
left outer join I_DivisionText as b on a.Division = b.Division
{
    key a.Division as OrganizationDivision,
    b.DivisionName
}
group by 
a.Division,
b.DivisionName
