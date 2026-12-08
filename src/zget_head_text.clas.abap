CLASS zget_head_text DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_sadl_exit_calc_element_read.
    INTERFACES if_oo_adt_classrun.

    CLASS-METHODS sales_order_headtext_data
      IMPORTING
        VALUE(salesorder)              TYPE i_salesdocumentitem-salesdocument
        VALUE(salesorderitemtextid)    TYPE string
      RETURNING
        VALUE(result12)                TYPE string
      RAISING
        cx_static_check.

    CLASS-METHODS sales_order_headtext_data2
       IMPORTING
        VALUE(salesorder)              TYPE i_salesdocumentitem-salesdocument
        VALUE(salesorderitemtextid)    TYPE string
      RETURNING
        VALUE(result12)                TYPE string
      RAISING
        cx_static_check.


            CLASS-METHODS sales_order_headtext_retrun
       IMPORTING
        VALUE(salesorder)              TYPE i_salesdocumentitem-salesdocument
        VALUE(salesorderitemtextid)    TYPE string
      RETURNING
        VALUE(result12)                TYPE string
      RAISING
        cx_static_check.

        CLASS-METHODS sales_quataion_item_text
       IMPORTING
        VALUE(salesorder)              TYPE i_salesdocumentitem-salesdocument
        VALUE(salesorderitem)              TYPE i_salesdocumentitem-SalesDocumentItem
        VALUE(salesorderitemtextid)    TYPE string
      RETURNING
        VALUE(result12)                TYPE string
      RAISING
        cx_static_check.

            CLASS-METHODS sales_QUATION_headtext_data2
       IMPORTING
        VALUE(salesorder)              TYPE i_salesdocumentitem-salesdocument
        VALUE(salesorderitemtextid)    TYPE string
      RETURNING
        VALUE(result12)                TYPE string
      RAISING
        cx_static_check.



ENDCLASS.



CLASS ZGET_HEAD_TEXT IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA(res) = zget_head_text=>sales_order_headtext_data( salesorder = '40000020' salesorderitemtextid = 'TX01' ).
  ENDMETHOD.


METHOD if_sadl_exit_calc_element_read~get_calculation_info.

APPEND 'SALESDOCUMENT' TO et_requested_orig_elements.


ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.

    DATA lt_original_data TYPE STANDARD TABLE OF zhead_text.

    lt_original_data = CORRESPONDING #( it_original_data ).

    LOOP AT lt_original_data ASSIGNING FIELD-SYMBOL(<ls_data>).

    <ls_data>-remark1 =  zget_head_text=>sales_order_headtext_data(  salesorder  = <ls_data>-salesdocument salesorderitemtextid = 'TX01' ).

    <ls_data>-remark2 =  zget_head_text=>sales_order_headtext_data( salesorder   = <ls_data>-salesdocument salesorderitemtextid = 'TX02' ).

    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_original_data ).

  ENDMETHOD.


  METHOD sales_order_headtext_data.

    DATA: lv_url   TYPE string,
          get_url  TYPE string,
          user     TYPE string,
          pass     TYPE string.

 lv_url = |https://{ cl_abap_context_info=>get_system_url( ) }|.

  get_url =
      |{ lv_url }/sap/opu/odata/sap/API_SALES_CONTRACT_SRV/|
      && |A_SalesContractText(SalesContract='{ salesorder }',Language='EN',LongTextID='{ salesorderitemtextid }')| .

    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    TRY.
        DATA(client) = zsd_authentication_token_irn=>create_client( get_url ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(req) = client->get_http_request(  ).
    req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    req->set_content_type( 'application/json' ).
    req->set_authorization_basic( i_username = user i_password = pass ).

    DATA: result911 TYPE string.
    TRY.
        result911 = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(error).
    ENDTRY.
    TRY.
        client->close(  ) .
      CATCH cx_web_http_client_error.
    ENDTRY.


    DATA longtext TYPE c LENGTH 5000 .
    FIELD-SYMBOLS:
      <data>   TYPE data,
      <field1> TYPE any,
      <field2> TYPE any,
      <field3> TYPE any,
      <field>  TYPE any.

    DATA(lr_res) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_res IS BOUND.
      ASSIGN lr_res->* TO <data>.

      ASSIGN COMPONENT `D` OF STRUCTURE <data>  TO   <field>    .
      IF sy-subrc = 0 .
        ASSIGN <field>->* TO <field1>  .
      ENDIF.
       ASSIGN COMPONENT `LONGTEXT` OF STRUCTURE <field1>  TO   <field3>    .
        IF sy-subrc = 0 .
          ASSIGN <field3>->* TO <field3>  .
          longtext = <field3> .
        ENDIF.
    ENDIF.

    result12 = longtext .

  ENDMETHOD.


    METHOD sales_QUATION_headtext_data2.

    DATA: lv_url   TYPE string,
          get_url  TYPE string,
          user     TYPE string,
          pass     TYPE string.

    lv_url = |https://{ cl_abap_context_info=>get_system_url( ) }|.
 get_url =
      |{ lv_url }/sap/opu/odata/sap/API_SALES_QUOTATION_SRV/|
      && |A_SalesQuotationText(SalesQuotation='{ salesorder }',|
      && |Language='EN',LongTextID='{ salesorderitemtextid }')|.
*    get_url =
*      |{ lv_url }/sap/opu/odata/sap/API_SALES_ORDER_SRV/|
*      && |A_SalesContractText(SalesContract='{ salesorder }',|
*      && |Language='EN',LongTextID='{ salesorderitemtextid }')|.


    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    TRY.
        DATA(client) = zsd_authentication_token_irn=>create_client( get_url ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(req) = client->get_http_request(  ).
    req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    req->set_content_type( 'application/json' ).
    req->set_authorization_basic( i_username = user i_password = pass ).

    DATA: result911 TYPE string.
    TRY.
        result911 = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(error).
    ENDTRY.
    TRY.
        client->close(  ) .
      CATCH cx_web_http_client_error.
    ENDTRY.


    DATA longtext TYPE c LENGTH 5000 .
    FIELD-SYMBOLS:
      <data>   TYPE data,
      <field1> TYPE any,
      <field2> TYPE any,
      <field3> TYPE any,
      <field>  TYPE any.

    DATA(lr_res) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_res IS BOUND.
      ASSIGN lr_res->* TO <data>.

      ASSIGN COMPONENT `D` OF STRUCTURE <data>  TO   <field>    .
      IF sy-subrc = 0 .
        ASSIGN <field>->* TO <field1>  .
      ENDIF.
       ASSIGN COMPONENT `LONGTEXT` OF STRUCTURE <field1>  TO   <field3>    .
        IF sy-subrc = 0 .
          ASSIGN <field3>->* TO <field3>  .
          longtext = <field3> .
        ENDIF.
    ENDIF.

    result12 = longtext .

  ENDMETHOD.


    METHOD sales_order_headtext_data2.

    DATA: lv_url   TYPE string,
          get_url  TYPE string,
          user     TYPE string,
          pass     TYPE string.

    lv_url = |https://{ cl_abap_context_info=>get_system_url( ) }|.

    get_url =
      |{ lv_url }/sap/opu/odata/sap/API_SALES_ORDER_SRV/|
      && |A_SalesOrderText(SalesOrder='{ salesorder }',|
      && |Language='EN',LongTextID='{ salesorderitemtextid }')|.
*    get_url =
*      |{ lv_url }/sap/opu/odata/sap/API_SALES_ORDER_SRV/|
*      && |A_SalesContractText(SalesContract='{ salesorder }',|
*      && |Language='EN',LongTextID='{ salesorderitemtextid }')|.


    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    TRY.
        DATA(client) = zsd_authentication_token_irn=>create_client( get_url ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(req) = client->get_http_request(  ).
    req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    req->set_content_type( 'application/json' ).
    req->set_authorization_basic( i_username = user i_password = pass ).

    DATA: result911 TYPE string.
    TRY.
        result911 = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(error).
    ENDTRY.
    TRY.
        client->close(  ) .
      CATCH cx_web_http_client_error.
    ENDTRY.


    DATA longtext TYPE c LENGTH 5000 .
    FIELD-SYMBOLS:
      <data>   TYPE data,
      <field1> TYPE any,
      <field2> TYPE any,
      <field3> TYPE any,
      <field>  TYPE any.

    DATA(lr_res) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_res IS BOUND.
      ASSIGN lr_res->* TO <data>.

      ASSIGN COMPONENT `D` OF STRUCTURE <data>  TO   <field>    .
      IF sy-subrc = 0 .
        ASSIGN <field>->* TO <field1>  .
      ENDIF.
       ASSIGN COMPONENT `LONGTEXT` OF STRUCTURE <field1>  TO   <field3>    .
        IF sy-subrc = 0 .
          ASSIGN <field3>->* TO <field3>  .
          longtext = <field3> .
        ENDIF.
    ENDIF.

    result12 = longtext .

  ENDMETHOD.


   METHOD sales_order_headtext_retrun.

    DATA: lv_url   TYPE string,
          get_url  TYPE string,
          user     TYPE string,
          pass     TYPE string.

    lv_url = |https://{ cl_abap_context_info=>get_system_url( ) }|.

    get_url =
      |{ lv_url }/sap/opu/odata/sap/API_CUSTOMER_RETURN_SRV/|
      && |A_CustomerReturnText(CustomerReturn='{ salesorder }',|
      && |Language='EN',LongTextID='{ salesorderitemtextid }')|.
*    get_url =
*      |{ lv_url }/sap/opu/odata/sap/API_SALES_ORDER_SRV/|
*      && |A_SalesContractText(SalesContract='{ salesorder }',|
*      && |Language='EN',LongTextID='{ salesorderitemtextid }')|.


    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    TRY.
        DATA(client) = zsd_authentication_token_irn=>create_client( get_url ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(req) = client->get_http_request(  ).
    req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    req->set_content_type( 'application/json' ).
    req->set_authorization_basic( i_username = user i_password = pass ).

    DATA: result911 TYPE string.
    TRY.
        result911 = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(error).
    ENDTRY.
    TRY.
        client->close(  ) .
      CATCH cx_web_http_client_error.
    ENDTRY.


    DATA longtext TYPE c LENGTH 5000 .
    FIELD-SYMBOLS:
      <data>   TYPE data,
      <field1> TYPE any,
      <field2> TYPE any,
      <field3> TYPE any,
      <field>  TYPE any.

    DATA(lr_res) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_res IS BOUND.
      ASSIGN lr_res->* TO <data>.

      ASSIGN COMPONENT `D` OF STRUCTURE <data>  TO   <field>    .
      IF sy-subrc = 0 .
        ASSIGN <field>->* TO <field1>  .
      ENDIF.
       ASSIGN COMPONENT `LONGTEXT` OF STRUCTURE <field1>  TO   <field3>    .
        IF sy-subrc = 0 .
          ASSIGN <field3>->* TO <field3>  .
          longtext = <field3> .
        ENDIF.
    ENDIF.

    result12 = longtext .

  ENDMETHOD.

  METHOD SALES_QUATAION_ITEM_TEXT.

   DATA: lv_url   TYPE string,
          get_url  TYPE string,
          user     TYPE string,
          pass     TYPE string.

    lv_url = |https://{ cl_abap_context_info=>get_system_url( ) }|.

    get_url =
      |{ lv_url }/sap/opu/odata/sap/API_SALES_QUOTATION_SRV/|
      && |A_SalesQuotationItemText(SalesQuotation='{ salesorder }',SalesQuotationItem='{ salesorderitem }',Language='EN',LongTextID='{ salesorderitemtextid }')| .

    user = 'ZSD_01'.
    pass = 'Kv5pj#lb~}&ksx5{d82X/6zzxG88N>>AEK2pQM2)'.

    TRY.
        DATA(client) = zsd_authentication_token_irn=>create_client( get_url ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(req) = client->get_http_request(  ).
    req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    req->set_content_type( 'application/json' ).
    req->set_authorization_basic( i_username = user i_password = pass ).

    DATA: result911 TYPE string.
    TRY.
        result911 = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(error).
    ENDTRY.
    TRY.
        client->close(  ) .
      CATCH cx_web_http_client_error.
    ENDTRY.


    DATA longtext TYPE c LENGTH 5000 .
    FIELD-SYMBOLS:
      <data>   TYPE data,
      <field1> TYPE any,
      <field2> TYPE any,
      <field3> TYPE any,
      <field>  TYPE any.

    DATA(lr_res) = /ui2/cl_json=>generate( json = result911 ).
    IF lr_res IS BOUND.
      ASSIGN lr_res->* TO <data>.

      ASSIGN COMPONENT `D` OF STRUCTURE <data>  TO   <field>    .
      IF sy-subrc = 0 .
        ASSIGN <field>->* TO <field1>  .
      ENDIF.
       ASSIGN COMPONENT `LONGTEXT` OF STRUCTURE <field1>  TO   <field3>    .
        IF sy-subrc = 0 .
          ASSIGN <field3>->* TO <field3>  .
          longtext = <field3> .
        ENDIF.
    ENDIF.

    result12 = longtext .

  ENDMETHOD.
ENDCLASS.
