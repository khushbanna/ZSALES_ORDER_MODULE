@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ship to party f4'
@Metadata.ignorePropagatedAnnotations: true
define view entity zship_party_f4 as select from I_CustomerSalesArea as a
left outer join I_Customer as k on a.Customer = k.Customer 
left outer join I_BusPartAddress as PART on PART.BusinessPartner = k.Customer 
left outer join I_Address_2 as m on m.AddressID = PART.AddressID
{
   key a.Customer as ShipToParty ,
   key PART.AddressID,
    key   a.DistributionChannel,
    key   a.Division,
       k.CustomerName as ship_topartyname,
        m.StreetPrefixName1,
        m.StreetPrefixName2,
        m.StreetSuffixName1,
        m.StreetSuffixName2,
        m.CityName as CityName
}
//where PartnerFunction = 'WE'

group by a.Customer,
         PART.AddressID,
         a.DistributionChannel,
         a.Division,
         k.CustomerName,
        m.StreetPrefixName1,
        m.StreetPrefixName2,
        m.StreetSuffixName1,
        m.StreetSuffixName2,
        m.CityName
