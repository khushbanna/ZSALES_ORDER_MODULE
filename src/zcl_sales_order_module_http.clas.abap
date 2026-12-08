class ZCL_SALES_ORDER_MODULE_HTTP definition
  public
  create public .

public section.

  TYPES: BEGIN OF ty,
             Material              TYPE string,
             ItemDes               TYPE string,
             SalesDocumentItem     TYPE i_SalesDocumentItem-SalesDocumentItem,
             Colour                TYPE string,
             Quantity              TYPE string,
             YardMt                TYPE string,
             Nature                TYPE string,
             Width                 TYPE string,
             UOM                   TYPE string,
             Plant                 TYPE string,
             FabricType            TYPE string,
             Rate                  TYPE string,
             DollarRate            TYPE string,
             OverallStatus         TYPE string,
             Remark                TYPE string,
             StyleNo               TYPE string,
             Date               TYPE string,
             Description           TYPE string,
           END OF ty.

    TYPES: item TYPE STANDARD TABLE OF ty WITH EMPTY KEY.

    TYPES: BEGIN OF ts,
             CreateWithRef            TYPE string,
             OrderType                TYPE string,
             SalesOrganization        TYPE string,
             DistributionChannel      TYPE string,
             Division                 TYPE string,
             SalesOffice              TYPE string,
             SalesGroup               TYPE string,
             Company                  TYPE string,
             SoldToParty              TYPE string,
             ShipToParty              TYPE string,
             soldtopartyAddressID  TYPE N LENGTH 10 ,
             shiptopartyAddressID  TYPE N LENGTH 10,
             MarketingPerson          TYPE string,
             CustReference            TYPE string,
             CustReferenceDate        TYPE string,
             Remark1                  TYPE string,
             Remark2                  TYPE string,
             BuyerName                TYPE string,
             TermsOfPayment           TYPE string,
             Incoterms                TYPE string,
             IncoTermsLoc             TYPE string,
             DocCurrency              TYPE string,
             CurrencyValue            TYPE string,
             NominatedNonNominated    TYPE string,
             Sustainability           TYPE string,
             Traceability             TYPE string,
             ExpectedDeliveryDate     TYPE string,
             CustomerGroup            TYPE string,
             OldSalesOrder            TYPE string,
             OverDelTol     TYPE string,
             MarketingHOD            TYPE string,
             Composition            TYPE string,
             OrderTypeNew         TYPE string,
             MyFirst_Table            TYPE item,
           END OF ts.

    INTERFACES if_http_service_extension.

    CLASS-DATA: fin_json    TYPE string,
                IT    TYPE string.

    TYPES: BEGIN OF respo1,
             salesorder TYPE string,
             error      TYPE string,
           END OF respo1.
    TYPES: BEGIN OF respo2,
             d TYPE respo1,
           END OF respo2.
    CLASS-DATA : wa_resp    TYPE respo2.

      DATA LV TYPE ts.

protected section.
private section.
ENDCLASS.



CLASS ZCL_SALES_ORDER_MODULE_HTTP IMPLEMENTATION.


  method IF_HTTP_SERVICE_EXTENSION~HANDLE_REQUEST.

    DATA: lv_body     TYPE string.
    DATA : respo      TYPE string .
    DATA : sourl      TYPE string .
    DATA : system_url TYPE string .
    DATA : user       TYPE string .
    DATA : pass       TYPE string .
    DATA : apirespo   TYPE string .
    DATA : saleorder  TYPE string .

******************************************************************************************************************
    DATA : wf  TYPE    i_salesorder-salesorder.
    DATA:json TYPE REF TO if_xco_cp_json_data.


    DATA(hs) = request->get_form_fields(  ).
    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    data(type)  = VALUE #( hs[ name = 'saction' ]-value OPTIONAL ) .
    wf   = value #( hs[ name = 'salesorderno' ]-value optional ) .


if type = 'Print'.

    DATA(pdf1) = zso_print=>read_posts( saleorder = wf ) .
    response->set_text( pdf1 ).

*********************************************************************************************************************
elseIF type = 'WithRef' or type = 'WithoutRef'.

          lv_body = request->get_text( ).
          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( LV ) ).


    DATA: get_urlship  TYPE string.

data(party) = LV-soldtoparty.
DATA messages TYPE STRING.
shift party left  deleting leading '0' .

IF ( lv-distributionchannel = '02' AND lv-division = '02' ) OR ( lv-distributionchannel = '01' AND lv-division = '03' )
OR ( lv-distributionchannel = '02' AND lv-division = '03' ) OR ( lv-distributionchannel = '07' AND lv-division = '02' )
OR ( lv-distributionchannel = '07' AND lv-division = '03' ).

IF LV-marketinghod = ''.
messages = | Maintain the Marketing HOD  | .
ELSEIF LV-marketingperson = ''.
messages = | Maintain the Marketing Person  | .
ENDIF.

ENDIF.

  SELECT SINGLE * FROM  zsustain_tmg_tab WITH PRIVILEGED ACCESS as b
  where B~sus_type = @LV-sustainability into @data(checksusb).
if checksusb-validation = ''.

SELECT SINGLE * FROM  zsustain_tmg_tab WITH PRIVILEGED ACCESS as b
  where B~suffix = @LV-sustainability into @checksusb.

eNDIF.
 if ( checksusb-validation = 'Yes' or checksusb-validation = '' ) and ( lv-distributionchannel = '01' or lv-distributionchannel = '02' ) and lv-division = '03'.

 SELECT SINGLE * FROM zcustvssscopetbl WITH PRIVILEGED ACCESS AS A
    WHERE A~customercode = @party and activenonactive = 'Active' AND A~addressid = @LV-soldtopartyaddressid
    and a~sdate <= @sy-datum and a~edate >= @sy-datum and a~sustype = @checksusb-sus_type  INTO @DATA(suscheck).

IF suscheck-customercode = ''.

     messages = |Sustainability is Not Active In TMG Bill To Party { LV-shiptoparty } | .

endif.


party = LV-shiptoparty.
shift party left  deleting leading '0' .

 SELECT SINGLE * FROM zcustvssscopetbl WITH PRIVILEGED ACCESS AS A
    WHERE A~customercode = @party and activenonactive = 'Active' AND A~addressid = @LV-shiptopartyaddressid
    and a~sdate <= @sy-datum and a~edate >= @sy-datum and a~sustype = @checksusb-sus_type  INTO @DATA(suscheckship).

IF suscheckship-customercode = ''.

     messages = | Sustainability is Not Active In TMG Ship To Party { LV-shiptoparty } | .

endif.

endif.

IF messages IS  INITIAL AND lv-distributionchannel <> '06' AND lv-division <> '04'
AND lv-division <> '06' AND lv-division <> '07'.

LOOP AT lv-myfirst_table INTO DATA(WA_RESPO_check) .

  SELECT SINGLE * FROM  I_ProductValuationBasic WITH PRIVILEGED ACCESS as b
  where B~ValuationArea = @WA_RESPO_check-plant and b~Product = @WA_RESPO_check-material
  AND ( b~MovingAveragePrice <> 0 or b~StandardPrice <> 0 ) into @data(valprice).

*  if valprice-Product = ''.
*  messages = | Material price must be maintained in the Material Master { WA_RESPO_check-material }. | .
*  ENDIF.

endloop.

endif.


IF messages IS NOT INITIAL.
  response->set_text( |Error { messages } | ).
ELSEIF messages is iNITIAL .

  get_urlship =
      |https://{ cl_abap_context_info=>get_system_url(  ) }:443/sap/opu/odata/sap/API_BUSINESS_PARTNER/A_BusinessPartnerAddress(BusinessPartner='{ LV-ShipToParty }',AddressID='{ lv-shiptopartyaddressid }')|.

    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    TRY.
        DATA(clientPARTship) = zsd_authentication_token_irn=>create_client( get_urlship ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(reqPARTship) = clientPARTship->get_http_request(  ).
    reqPARTship->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    reqPARTship->set_content_type( 'application/json' ).
    reqPARTship->set_authorization_basic( i_username = user i_password = pass ).

    DATA: result911PARTship TYPE string.
    TRY.
        result911PARTship = clientPARTship->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(errorPARTship).
    ENDTRY.
    TRY.
        clientPARTship->close(  ) .
      CATCH cx_web_http_client_error.
    ENDTRY.


      DATA PARTNETRADUUIDship TYPE c LENGTH 5000 .
    FIELD-SYMBOLS:
      <dataPARTship>   TYPE data,
      <field1PARTship> TYPE any,
      <field2PARTship> TYPE any,
      <field3PARTship> TYPE any,
      <fieldPARTship>  TYPE any.

    DATA(lr_resship) = /ui2/cl_json=>generate( json = result911PARTship ).
    IF lr_resship IS BOUND.
      ASSIGN lr_resship->* TO <dataPARTship>.

      ASSIGN COMPONENT `D` OF STRUCTURE <dataPARTship>  TO   <fieldPARTship>    .
      IF sy-subrc = 0 .
        ASSIGN <fieldPARTship>->* TO <field1PARTship>  .
      ENDIF.
       ASSIGN COMPONENT `ADDRESSUUID` OF STRUCTURE <field1PARTship>  TO   <field3PARTship>    .
        IF sy-subrc = 0 .
          ASSIGN <field3PARTship>->* TO <field3PARTship>  .
          PARTNETRADUUIDship = <field3PARTship> .
        ENDIF.
    ENDIF.



    DATA: get_url  TYPE string.


  get_url =
      |https://{ cl_abap_context_info=>get_system_url(  ) }:443/sap/opu/odata/sap/API_BUSINESS_PARTNER/A_BusinessPartnerAddress(BusinessPartner='{ LV-soldtoparty }',AddressID='{ lv-soldtopartyAddressID }')|.

    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    TRY.
        DATA(clientPART) = zsd_authentication_token_irn=>create_client( get_url ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(reqPART) = clientPART->get_http_request(  ).
    reqPART->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    reqPART->set_content_type( 'application/json' ).
    reqPART->set_authorization_basic( i_username = user i_password = pass ).

    DATA: result911PART TYPE string.
    TRY.
        result911PART = clientPART->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(errorPART).
    ENDTRY.
    TRY.
        clientPART->close(  ) .
      CATCH cx_web_http_client_error.
    ENDTRY.


      DATA PARTNETRADUUID TYPE c LENGTH 5000 .
    FIELD-SYMBOLS:
      <dataPART>   TYPE data,
      <field1PART> TYPE any,
      <field2PART> TYPE any,
      <field3PART> TYPE any,
      <fieldPART>  TYPE any.

    DATA(lr_res) = /ui2/cl_json=>generate( json = result911PART ).
    IF lr_res IS BOUND.
      ASSIGN lr_res->* TO <dataPART>.

      ASSIGN COMPONENT `D` OF STRUCTURE <dataPART>  TO   <fieldPART>    .
      IF sy-subrc = 0 .
        ASSIGN <fieldPART>->* TO <field1PART>  .
      ENDIF.
       ASSIGN COMPONENT `ADDRESSUUID` OF STRUCTURE <field1PART>  TO   <field3PART>    .
        IF sy-subrc = 0 .
          ASSIGN <field3PART>->* TO <field3PART>  .
          PARTNETRADUUID = <field3PART> .
        ENDIF.
    ENDIF.

* SELECT SINGLE * FROM zcustvssscopetbl WITH PRIVILEGED ACCESS AS A
*    WHERE A~customercode = @lv-soldtoparty and activenonactive = 'ACTIVE' INTO @DATA(suscheck).

*  if lv-sustainability <> suscheck-sustype .
*    response->set_text( |Error Sustainability is Not Active In TMG| ).
*  else.


data(createby) = cl_abap_context_info=>get_user_technical_name( ).

data reqate type string.
if lv-expecteddeliverydate <> ''.
reqate = |{ lv-expecteddeliverydate }T00:00:00|.
endIF.

data custdate type string.
if lv-custreferencedate <> ''.
custdate = |{ lv-custreferencedate }T00:00:00|.
endIF.

READ TABLE lv-myfirst_table INTO DATA(PLADA) INDEX 1.
    respo = '{' &&
        |"SalesOrderType": "OR",|
&&        |"SalesOrganization": "{ lv-salesorganization }",|
&&        |"DistributionChannel": "{ lv-distributionchannel }",|
&&        |"OrganizationDivision": "{ lv-division }",|
&&        |"SalesGroup": "{ lv-salesgroup }",|
&&        |"SalesOffice": "{ lv-salesoffice }",|
&&        |"PurchaseOrderByCustomer": "{ lv-custreference }",| .

if lv-custreferencedate <> ''.
  respo = respo
&&        |"CustomerPurchaseOrderDate": "{ lv-custreferencedate }T00:00:00",| .
endIF.

  respo = respo

&&        |"SalesOrderDate": "{ sy-datum+0(4) && '-' && sy-datum+4(2) && '-'  && sy-datum+6(2) }T00:00:00",| .

if lv-expecteddeliverydate <> ''.
  respo = respo &&
        |"RequestedDeliveryDate": "{ reqate }",| .
endIF.
   respo = respo

&&        |"TransactionCurrency": "{ lv-doccurrency }",|
&&        |"IncotermsClassification": "{ lv-incoterms }",|
&&        |"IncotermsLocation1": "{ lv-incotermsloc }",|
&&        |"CustomerPaymentTerms": "{ lv-termsofpayment }",|
&&        |"SoldToParty": "{ lv-soldtoparty }",|
&&        |"CustomerGroup": "{ lv-customergroup }",|

&&        |"YY1_CreatedBy_SDH": "{ createby }",|
&&        |"YY1_BuyerName_SDH": "{ lv-buyername }",|
&&        |"YY1_NominatedNonNomina_SDH": "{ lv-nominatednonnominated }",|
&&        |"YY1_Sustainablity_SDH": "{ lv-Sustainability }",|
&&        |"YY1_Traceability_SDH": "{ lv-traceability }",|
&&        |"YY1_OldSalesOrder_SDH": "{ lv-OldSalesOrder }",|
&&        |"YY1_PlantforNR_SDH": "{ PLADA-plant }",|
&&        |"YY1_OrderType_SDH": "{ lv-ordertypenew }",|
&&        |"YY1_Composition_SDH": "{ lv-Composition }",|
&&        |"YY1_OverdelivTolerance_SDH": "{ lv-overdeltol }",|
&&        |"to_Item": |
&&        '{'
&&        |"results":[  | .

    DATA: tabix2 TYPE sy-tabix,
          PRATE   TYPE P DECIMALS 2,
          RRATE   TYPE P DECIMALS 2,
          DRATE   TYPE P DECIMALS 2,
          WRATE   TYPE P DECIMALS 2.

    data(len) = lines( lv-myfirst_table ).

LOOP AT lv-myfirst_table INTO DATA(WA_RESPO) .

data ref(10) type C.
ref = lv-createwithref.
if wa_respo-width = ''.
wa_respo-width = '0.00'.
endIF.

selECT sinGLE * from ZPRODUCT_SAELS wiTH PRIVILEGED ACCESS WHERE Product = @wa_respo-material  into @data(mat).

if lv-distributionchannel = '02' OR lv-distributionchannel = '07'.

IF wa_respo-dollarrate <> 0 .
wa_respo-rate = wa_respo-dollarrate.
ENDIF.

ENDIF.

IF     MAT-FirstSalesSpecProductGroup = 'P'.
PRATE = WA_RESPO-rate.
ELSEIF MAT-FirstSalesSpecProductGroup = 'R'.
RRATE = WA_RESPO-rate.
ELSEIF MAT-FirstSalesSpecProductGroup = 'D'.
DRATE = WA_RESPO-rate.
ELSEIF MAT-FirstSalesSpecProductGroup = 'W'.
WRATE = WA_RESPO-rate.
ENDIF.

      tabix2 = tabix2 + 1.
      respo = respo &&
           '{'
&&        |"Material": "{ WA_RESPO-material }",|
&&        |"MaterialByCustomer": "{ WA_RESPO-styleno }",|
&&        |"BillingDocumentDate": "{ WA_RESPO-date }T00:00:00",|
&&        |"SalesOrderItemText": "{ WA_RESPO-itemdes }",| .

if WA_RESPO-uom = 'YD'.
respo = respo
&&        |"RequestedQuantity":  "{ WA_RESPO-yardmt }",|   .
ELSE.
respo = respo
&&        |"RequestedQuantity":  "{ WA_RESPO-quantity }",|   .
ENDIF.
respo = respo
&&        |"RequestedQuantityUnit": "{ WA_RESPO-uom }",|
"&&        |"OverdelivTolrtdLmtRatioInPct": "5",|
&&        |"ProductionPlant": "{ wa_respo-plant }",| .

if type = 'WithRef' .
           respo = respo
&&        |"YY1_WhiteRate_SDI": "{ WRATE }",|
&&        |"YY1_DyedRate_SDI": "{ DRATE }",|
&&        |"YY1_PrintRate_SDI": "{ PRATE }",|
&&        |"YY1_RFDRate_SDI": "{ RRATE }",|
&&        |"YY1_ReferenceSalesCont_SDI": "{ ref }",|
&&        |"YY1_ReferenceSalesCon1_SDI": "{ '000010' }",| .
endif.
respo = respo
&&        |"YY1_COLOR_SDI": "{ wa_respo-colour }",|
&&        |"YY1_NATURE_SDI": "{ wa_respo-nature }",|
&&        |"YY1_Width_SDI": "{ wa_respo-width }",|


&&         |   "to_PricingElement":    |
&&          '{'
&&         |      "results": [   |
&&         '{'


&&         |            "ConditionType": "ZR00",   |
&&         |            "ConditionRateValue": "{ wa_respo-rate }"   |

&&           '}]}' .

"&&          |  "to_SalesContract": null,|

if wa_respo-remark <> '' and wa_respo-description <> ''.
      respo = respo

&&          |  ,"to_Text": |
&&             '{'
&&          |     "results": |
&&             '['
&&             '{'
&&          |           "Language": "E",|
&&          |           "LongTextID": "0001",|
&&          |           "LongText": "{ wa_respo-remark }"|
&&           '}'

&&             '{'
&&          |           "Language": "E",|
&&          |           "LongTextID": "0001",|
&&          |           "LongText": "{ wa_respo-description }"|
&&           '}'

&&         ']}' .

elseIF wa_respo-remark <> '' .
    respo = respo
&&          |  ,"to_Text": |
&&             '{'
&&          |     "results": |
&&             '['
&&             '{'
&&          |           "Language": "E",|
*&&          |           "LongTextID": "TX02",|
&&          |           "LongTextID": "0001",|
&&          |           "LongText": "{ wa_respo-remark }"|
&&           '}'
&&         ']}' .

elseiF wa_respo-description <> '' .
    respo = respo
&&          |  ,"to_Text": |
&&             '{'
&&          |     "results": |
&&             '['
&&             '{'
&&          |           "Language": "E",|
&&          |           "LongTextID": "0001",|
&&          |           "LongText": "{ wa_respo-description }"|
&&           '}'
&&         ']}' .

endif.

      respo = respo
&& '}' .


      IF tabix2 = len.
        respo = respo && ''.
      ELSE.
        respo = respo && ','.
      ENDIF.
clear : wa_respo,mat,WRATE,DRATE,RRATE,PRATE.
ENDLOOP.

    respo = respo && ']},'


&& |   "to_Partner": |
&&       '{ '
&& |      "results": [| .

if LV-marketingperson <> '' .
respo = respo
&&      '{'
&& |            "PartnerFunction": "ZE",|
&& |            "Customer": "",|
&& |            "Supplier": "",|
&& |            "Personnel": "{ LV-marketingperson }",|
&& |            "ContactPerson": ""|
"&& |            "to_SalesContract": null|
&&      '},' .

endif.

if LV-marketinghod <> '' .
respo = respo
&&      '{'
&& |            "PartnerFunction": "ZH",|
&& |            "Customer": "",|
&& |            "Supplier": "",|
&& |            "Personnel": "{ LV-marketinghod }",|
&& |            "ContactPerson": ""|
"&& |            "to_SalesContract": null|
&&      '},' .

endif.

respo = respo

&&      '{'
&& |            "PartnerFunction": "WE",|
&& |            "Customer": "{ LV-shiptoparty }",|
*&& |            "Supplier": "",|
*&& |            "Personnel": "{ LV-shiptoparty }",|
&& | "BusinessPartnerAddressUUID" : "{ PARTNETRADUUIDship }",|
*&& |            "AddressID": "{ '1748' }",|
&& |            "ContactPerson": ""|
"&& |            "to_SalesContract": null|
&&      '},'

&&      '{'
&& |            "PartnerFunction": "RE",|
&& |            "Customer": "{ LV-soldtoparty }",|
*&& |            "Supplier": "",|
*&& |            "Personnel": "{ LV-shiptoparty }",|
&& | "BusinessPartnerAddressUUID" : "{ PARTNETRADUUID }",|
*&& |            "AddressID": "{ '1748' }",|
&& |            "ContactPerson": ""|
"&& |            "to_SalesContract": null|
&&      '}'

&& |      ]|
&& '}' .

if LV-remark1 <> '' and LV-remark2 <> '' .
      respo = respo


&& |   ,"to_Text": |
&&   '{'
&& |      "results": [  |
&&   '{'
&& |            "Language": "E",|
&& |            "LongTextID": "TX01",|
&& |            "LongText": "{ LV-remark1 }"|
"&& |            "to_SalesContract": null|
&&        '},'

&&   '{'
&& |            "Language": "E",|
&& |            "LongTextID": "TX02",|
&& |            "LongText": "{ LV-remark2 }"|
"&& |            "to_SalesContract": null|
&&        '}'


&&      ']'
&&   '}' .

elseIF LV-remark1 <> '' .

      respo = respo


&& |   ,"to_Text": |
&&   '{'
&& |      "results": [  |
&&   '{'
&& |            "Language": "E",|
&& |            "LongTextID": "TX01",|
&& |            "LongText": "{ LV-remark1 }"|
"&& |            "to_SalesContract": null|
&&        '}'

&&      ']'
&&   '}' .



elseiF LV-remark2 <> '' .

      respo = respo


&& |   ,"to_Text": |
&&   '{'
&& |      "results": [  |

&&   '{'
&& |            "Language": "E",|
&& |            "LongTextID": "TX02",|
&& |            "LongText": "{ LV-remark2 }"|
"&& |            "to_SalesContract": null|
&&        '}'


&&      ']'
&&   '}' .



endIF.
   respo = respo

&&   '}'.



condENSE respo .



    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    system_url = |https://{ cl_abap_context_info=>get_system_url( ) }|.
    system_url = |{ system_url }/sap/opu/odata/sap/API_SALES_ORDER_SRV/A_SalesOrder|.

    TRY.
        DATA(get_client) = zsd_authentication_token_irn=>create_client( system_url ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(get_req) = get_client->get_http_request(  ).
    get_req->set_header_field( i_name  = 'x-csrf-token'           i_value = 'fetch' ).
    get_req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    get_req->set_content_type( 'application/json' ).
    get_req->set_authorization_basic( i_username = user i_password = pass ).

      TRY.
        DATA(lo_web_http_response1) = get_client->execute( if_web_http_client=>get ).
        DATA(token) = lo_web_http_response1->get_header_field( i_name = 'x-csrf-token' ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(error).
    ENDTRY.
    DATA(req) = get_client->get_http_request( ).
    req->set_header_field( i_name  = 'x-csrf-token'       i_value = token ).
    req->set_header_field( i_name  = 'DataServiceVersion' i_value = '2.0' ).
    req->set_header_field( i_name  = 'Accept'             i_value = 'application/json' ).
    req->set_authorization_basic( i_username = user i_password = pass ).
    req->set_content_type( 'application/json' ).
    req->set_text( respo ).

    apirespo = get_client->execute( if_web_http_client=>post )->get_text( ).

    "    DATA(post_resp) = lo_client->execute( i_method = if_web_http_client=>post ).

    xco_cp_json=>data->from_string( apirespo )->write_to( REF #(  wa_resp ) ).
    saleorder = wa_resp-d-salesorder .
    FIELD-SYMBOLS:
      <data>  TYPE data,
      <data2> TYPE data,
      <data3> TYPE data,
      <data4> TYPE data,
      <field> TYPE any,
      <error> TYPE any.
      data err type string.
    IF saleorder IS INITIAL.
      DATA(lr_d1) = /ui2/cl_json=>generate( json = apirespo ).
      IF lr_d1 IS BOUND.
        ASSIGN lr_d1->* TO <data>.
        ASSIGN COMPONENT `ERROR` OF STRUCTURE <data>  TO   <data2>    .
        IF sy-subrc = 0 .
          ASSIGN <data2>->* TO <data3>  .
          IF sy-subrc = 0 .
          ASSIGN COMPONENT `INNERERROR` OF STRUCTURE <data3>  TO   <data4>.
          IF sy-subrc = 0 .
           ASSIGN <data4>->* TO <field>.
            IF sy-subrc = 0 .
             ASSIGN COMPONENT `ERRORDETAILS` OF STRUCTURE <field>  TO   <data4>.
            ASSIGN <data4>->* TO <field>.
            IF sy-subrc = 0 .
            LOOP AT <field> ASSIGNING FIELD-SYMBOL(<fs>).
                ASSIGN <fs>->* TO FIELD-SYMBOL(<fs1>) .
                ASSIGN COMPONENT `MESSAGE` OF STRUCTURE <fs1> TO <field>    .
                IF sy-subrc = 0.
                  ASSIGN COMPONENT `VALUE` OF STRUCTURE <data> TO <field>.
                  ASSIGN <field>->* TO <data>.
                  err = err && cl_abap_char_utilities=>cr_lf && <data> .
                ENDIF.
              ENDLOOP.
            ENDIF.
           ENDIF.
          ELSE.

          IF sy-subrc = 0 .
            ASSIGN COMPONENT `MESSAGE` OF STRUCTURE <data3>  TO   <data4>.
            ASSIGN <data4>->* TO <field>.
            IF sy-subrc = 0 .
              ASSIGN COMPONENT `VALUE` OF STRUCTURE  <field> TO   <error>.
              ASSIGN <error>->* TO <error>.
              CONCATENATE 'Sales Order Error :-' <error> INTO err .

*                CLEAR:wa_resp.
            ENDIF.
          ENDIF.

           ENDIF.
           ENDIF.
        ENDIF.
      ENDIF.
    response->set_text( |Error { err } | ).


      else.
    response->set_text( |Success- Sales Order Document {  saleorder }| ).

"""""""""""""""""""""""""""""Mail
DATA : so TYPE I_SalesDocument-SalesDocument.
 so = saleorder.
TRY.
          zcl_sd_so_print_mail=>mail( saleorderno = so  ).
          zcl_wtsp_auto_class=>wtspmsjso( sonumber =  so ) .

        CATCH cx_static_check INTO DATA(lx_mail_error).
      ENDTRY.
""""""""""""""""""""""""""""""mail class end


clear : system_url,system_url,get_client,get_req,lo_web_http_response1,token,respo.
respo =
   |{ '{'  }                                      |   &&
   |   "d": { '{'  }     |   &&
   |      "Customer": "{ LV-shiptoparty }" ,  |   &&
   |      "AddressID": "1748"   |   &&
   |   { '}'  }     |   &&
   |{ '}'  }    |  .
condENSE respo .

    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    system_url = |https://{ cl_abap_context_info=>get_system_url( ) }|.
    system_url = |{ system_url }/sap/opu/odata/sap/API_SALES_ORDER_SRV/A_SalesOrderHeaderPartner(SalesOrder=%27{ saleorder }%27,PartnerFunction=%27WE%27)|.


    TRY.
       get_client = zsd_authentication_token_irn=>create_client( system_url ).
      CATCH cx_static_check.
    ENDTRY.

    get_req = get_client->get_http_request(  ).
    get_req->set_header_field( i_name  = 'x-csrf-token'           i_value = 'fetch' ).
    get_req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    get_req->set_content_type( 'application/json' ).
    get_req->set_authorization_basic( i_username = user i_password = pass ).

clear : error,req.
      TRY.
        lo_web_http_response1 = get_client->execute( if_web_http_client=>get ).
        token = lo_web_http_response1->get_header_field( i_name = 'x-csrf-token' ).
      CATCH cx_web_http_client_error cx_web_message_error INTO error.
    ENDTRY.
    req = get_client->get_http_request( ).
    req->set_header_field( i_name  = 'x-csrf-token'       i_value = token ).
    req->set_header_field( i_name  = 'DataServiceVersion' i_value = '2.0' ).
    req->set_header_field( i_name  = 'Accept'             i_value = 'application/json' ).
    req->set_authorization_basic( i_username = user i_password = pass ).
    req->set_content_type( 'application/json' ).
    req->set_text( respo ).

    apirespo = get_client->execute( if_web_http_client=>patch )->get_text( ).




ENDIF.
endif.
endif.
*endIF.

  endmethod.
ENDCLASS.
