CLASS zcl_int_flow_handler_0102 DEFINITION
  PUBLIC
  INHERITING FROM zcl_handler_integration_file FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS process REDEFINITION.

  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_INT_FLOW_HANDLER_0102 IMPLEMENTATION.


  METHOD process.
    DATA rl_cscn TYPE if_com_scenario_factory=>ty_query-cscn_id_range.

*    DATA(wl_file) = me->x_integrationdata-FileContent.
    DATA xl_request_item       TYPE zfile_out_req_item.


*    DATA(wl_file_base64) = zcl_decodificaciones=>hexadecimal_to_base64( i_content_hexadecimal = wl_file ).

    rl_cscn = VALUE #( ( sign = 'I' option = 'EQ' low = 'ZCS_INTFILE_IS_KYRIBA' ) ).
    DATA(lo_factory) = cl_com_arrangement_factory=>create_instance( ).
    lo_factory->query_ca( EXPORTING is_query           = VALUE #( cscn_id_range = rl_cscn )
                          IMPORTING et_com_arrangement = DATA(tl_ca) ).

    IF tl_ca IS INITIAL.
      RETURN.
    ENDIF.

    READ TABLE tl_ca INTO DATA(lo_ca) INDEX 1.

    DATA(wl_com_id) = lo_ca->get_comm_scenario_id( ).
    DATA(wl_com_system) = lo_ca->get_comm_system_id( ).
    DATA(tl_com_oservice) = lo_ca->get_outbound_services( ).

    LOOP AT tl_com_oservice INTO DATA(xl_oservice) WHERE id CS me->x_integrationdata-IntegrationFlow.
      EXIT.  " ZAPI_INTEGRATIONFILES_0102_SPRX
    ENDLOOP.

    TRY.
        DATA(lo_destination) = cl_soap_destination_provider=>create_by_comm_arrangement(
                                   comm_scenario  = wl_com_id
                                   service_id     = xl_oservice-id
                                   comm_system_id = wl_com_system ).
      CATCH cx_soap_destination_error.
        " handle exception
    ENDTRY.

    TRY.
        DATA(lo_proxy) = NEW zco_file_outbound_handler( destination = lo_destination ).
      CATCH cx_ai_system_fault INTO DATA(xl_system_fault_proxy). " TODO: variable is assigned but never used (ABAP cleaner)
        r_response-status  = zcl_integration_file=>integration_status-error.
        r_response-message = xl_system_fault_proxy->get_longtext( ).
    ENDTRY.

    GET TIME STAMP FIELD DATA(wl_timestamp_ext).

    xl_request_item = VALUE #(
        integration_flow    = me->x_integrationdata-IntegrationFlow
        operation           = 'UPLOAD'
        target_folder       = |/in|
        file_name           = me->x_integrationdata-FileName
        file_date           = wl_timestamp_ext
        sender_file_content = me->x_integrationdata-FileContentBase64
        file_extension      = |CSV|  ).

    DATA(xl_request) = VALUE zfile_outbound_request( ).

    APPEND xl_request_item TO xl_request-file_request.

    TRY.
        lo_proxy->execute( EXPORTING input  = xl_request
                           " TODO: variable is assigned but never used (ABAP cleaner)
                           IMPORTING output = DATA(xl_response) ).

      CATCH cx_soap_destination_error.
        r_response-status  = zcl_integration_file=>integration_status-error.
        r_response-message = |Destination error: { xl_system_fault_proxy->get_longtext( ) }|.

      CATCH cx_ai_system_fault INTO DATA(lo_system_fault).
        r_response-status  = zcl_integration_file=>integration_status-error.
        r_response-message = |System fault: { xl_system_fault_proxy->get_longtext( ) }|.
    ENDTRY.

    r_response-status  = zcl_integration_file=>integration_status-success.
    r_response-message = 'Request successfully sent to SFTP'.

  ENDMETHOD.
ENDCLASS.
