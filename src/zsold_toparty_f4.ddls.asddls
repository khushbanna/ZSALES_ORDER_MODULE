@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSOLD_TOPARTY_F4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSOLD_TOPARTY_F4 as select from I_SalesDocumentItem as a
left outer join I_Customer as b on a.SoldToParty = b.Customer
left outer join I_Address_2 as c on c.AddressID = b.AddressID
{
    key a.SoldToParty,
        b.CustomerName,
        c.StreetPrefixName1,
        c.StreetPrefixName2,
        c.StreetSuffixName1,
        c.StreetSuffixName2,
        c.CityName
}

where a.SalesDocumentType = 'KM'

group by
        a.SoldToParty,
        b.CustomerName,
        c.StreetPrefixName1,
        c.StreetPrefixName2,
        c.StreetSuffixName1,
        c.StreetSuffixName2,
        c.CityName
