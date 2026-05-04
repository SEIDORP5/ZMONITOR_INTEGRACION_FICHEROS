CLASS zcl_int_flow_handler_0101 DEFINITION
  PUBLIC
  INHERITING FROM zcl_handler_integration_file FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS process REDEFINITION.

  PROTECTED SECTION.

  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_INT_FLOW_HANDLER_0101 IMPLEMENTATION.


  METHOD process.

    DATA(wl_file_utf8) = zcl_decodificaciones=>hexadecimal_to_utf8( i_content_hexadecimal =  me->x_integrationdata-FileContent ).

    DATA(lo_kb_posting) = NEW zcl_kb_posting( ).

    TRY.
        lo_kb_posting->ip_decodefile( EXPORTING ip_filename =  me->x_integrationdata-FileName
                                                ip_file          = wl_file_utf8
                                      IMPORTING et_kb_je_create  = DATA(tl_create_je)
                                                et_kb_jei_create = DATA(tl_create_jei) ).

      CATCH cx_uuid_error INTO DATA(lo_uuid_error).

    ENDTRY.

    lo_kb_posting->ip_create_eml( it_kb_je_create  = tl_create_je
                                  it_kb_jei_create = tl_create_jei ).

    r_response-status  = zcl_integration_file=>integration_status-success.
    r_response-message = 'Fichero enviado al cockpit'.

  ENDMETHOD.
ENDCLASS.
