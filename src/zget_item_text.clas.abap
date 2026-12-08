CLASS zget_item_text DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.


      CLASS-METHODS :
  Sales_Order_ItemText_DATA
   IMPORTING
  VALUE(SalesOrder)           TYPE I_SalesDocumentItem-SalesDocument
        SalesOrderItem        TYPE I_SalesDocumentItem-SalesDocumentItem
               VALUE(salesorderitemtextid)    TYPE string
  RETURNING VALUE(result12) TYPE string
  RAISING   cx_static_check .

    INTERFACES : if_sadl_exit_calc_element_read .
    INTERFACES : if_oo_adt_classrun .

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZGET_ITEM_TEXT IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main .

* DATA(RES) =  me->Sales_Order_ItemText_DATA( salesorder = '2100000105'  SalesOrderItem = '000010'  salesorderitemtextid  = 'TX08' ) .
 DATA(RES) =  me->Sales_Order_ItemText_DATA( salesorder = '0020000007'  SalesOrderItem = '000010'  salesorderitemtextid  = 'ZB02' ) .

  ENDMETHOD.


METHOD if_sadl_exit_calc_element_read~get_calculation_info.

APPEND 'SALESDOCUMENT' TO et_requested_orig_elements.
APPEND 'SALESDOCUMENTITEM' TO et_requested_orig_elements.


ENDMETHOD.


    METHOD if_sadl_exit_calc_element_read~calculate.

    DATA lt_original_data TYPE STANDARD TABLE OF zitem_text  .

    lt_original_data = CORRESPONDING #( it_original_data ).



*    LOOP AT lt_original_data ASSIGNING FIELD-SYMBOL(<ls_original_data>).
*
*
**    <ls_original_data>-remark = me->sales_order_itemtext_data( salesorder = <ls_original_data>-SalesDocument salesorderitem = <ls_original_data>-SalesDocumentItem   longtextid = <ls_original_data>-longtextid ).
*
*
*    ENDLOOP.

    ct_calculated_data = CORRESPONDING #( lt_original_data ).

  ENDMETHOD.


  METHOD Sales_Order_ItemText_DATA .



    DATA : get_url TYPE string .
    DATA : user TYPE string .
    DATA : pass TYPE string .
    DATA: lv_url TYPE string .


    lv_url   =  'https://' && cl_abap_context_info=>get_system_url(  ) .
*    get_url = |{ lv_url }/sap/opu/odata/sap/API_SALES_CONTRACT_SRV/A_SalesContractItemText(SalesContract=%27{ salesorder }%27,SalesContractItem=%27{ salesorderitem }%27,Language='EN',LongTextID='0001')|.
    get_url = |{ lv_url }/sap/opu/odata/sap/API_SALES_CONTRACT_SRV/A_SalesContractItemText(SalesContract=%27{ salesorder ALPHA = OUT }%27,SalesContractItem=%27{ salesorderitem ALPHA = OUT  }%27,Language='EN',LongTextID='{ salesorderitemtextid }')|.
    CONDENSE get_url NO-GAPS.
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
