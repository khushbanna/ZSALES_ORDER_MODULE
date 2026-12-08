@AbapCatalog.sqlViewName: 'YDISF4'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds For ZDIST_F4'
@Metadata.ignorePropagatedAnnotations: true
define view ZDIST_F4_sales_order as select from I_DistributionChannel as a 
left outer join I_DistributionChannelText as b on a.DistributionChannel = b.DistributionChannel
{
    key a.DistributionChannel,
        b.DistributionChannelName
} 
group by 
a.DistributionChannel,
b.DistributionChannelName
