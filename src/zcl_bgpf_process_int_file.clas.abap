CLASS zcl_bgpf_process_int_file DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_bgmc_op_single_tx_uncontr.

    METHODS constructor
      IMPORTING it_integration_file TYPE zcl_integration_file=>tyt_integration_file_keys.

    CLASS-METHODS run_via_bgpf_uncontrolled
      IMPORTING it_rap_bo_entity_key            TYPE   zcl_integration_file=>tyt_integration_file_keys
      RETURNING VALUE(r_process_monitor_string) TYPE string
      RAISING   cx_bgmc.

  PRIVATE SECTION.
    DATA mt_integration_file TYPE zcl_integration_file=>tyt_integration_file_keys.
ENDCLASS.



CLASS ZCL_BGPF_PROCESS_INT_FILE IMPLEMENTATION.


  METHOD constructor.
    mt_integration_file = it_integration_file.
  ENDMETHOD.


  METHOD if_bgmc_op_single_tx_uncontr~execute.
    DATA tl_update_integration_file TYPE TABLE FOR UPDATE ZR_IntegrationFile.
    DATA xl_integrationdata type ZR_IntegrationFile.

    SELECT FROM ZR_IntegrationFile WITH
      PRIVILEGED ACCESS
*      FIELDS Uuid, IntegrationFlow, FileContent
      FIELDS *
      FOR ALL ENTRIES IN @mt_integration_file
      WHERE uuid = @mt_integration_file-uuid
      INTO CORRESPONDING FIELDS OF TABLE @tl_update_integration_file.

    LOOP AT tl_update_integration_file ASSIGNING FIELD-SYMBOL(<integration_file>).
     xl_integrationdata = CORRESPONDING #(  <integration_file>  ).
      <integration_file>-FileProcessStartTime = cl_fdt_obj_system_variables=>get_current_timestamp( )-timestamp.
      TRY.
          DATA(lo_handler_integration_file) = zcl_handler_integration_file=>get_handler(
                                                    ix_integrationdata = xl_integrationdata  ).

          DATA(response) = lo_handler_integration_file->process( ).
          <integration_file>-IntegrationStatus    = response-status.
          <integration_file>-IntegrationStatusMsg = response-message.
        CATCH cx_sy_create_object_error INTO DATA(lx_sy_create_object_error).
          " ERROR PORQUE NO EXISTE LA CLASE DE LA INTEGRACIÓN
          <integration_file>-FileProcessStatusMsg = lx_sy_create_object_error->get_longtext( ).
          <integration_file>-IntegrationStatus    = zcl_integration_file=>integration_status-error.
      ENDTRY.
      <integration_file>-FileProcessEndTime = cl_fdt_obj_system_variables=>get_current_timestamp( )-timestamp.
      <integration_file>-FileProcessTime    = zcl_time=>convert_seconds_to_time(
          cl_abap_tstmp=>subtract( tstmp1 = <integration_file>-FileProcessEndTime
                                   tstmp2 = <integration_file>-FileProcessStartTime  ) ).
    ENDLOOP.

    MODIFY ENTITIES OF ZR_IntegrationFile
           ENTITY IntegrationFile
           UPDATE FIELDS ( IntegrationStatus
                           IntegrationStatusMsg
                           FileProcessStatusMsg
                           FileProcessStartTime
                           FileProcessEndTime
                           FileProcessTime )
           WITH tl_update_integration_file
           " TODO: variable is assigned but never used (ABAP cleaner)
           FAILED DATA(failed)
           " TODO: variable is assigned but never used (ABAP cleaner)
           REPORTED DATA(reported).

    COMMIT ENTITIES.
  ENDMETHOD.


  METHOD run_via_bgpf_uncontrolled.
    CHECK it_rap_bo_entity_key IS NOT INITIAL.
    DATA(process_monitor) = cl_bgmc_process_factory=>get_default( )->create(
                                              )->set_name( |Procesar Ficheros Integraciones|
                                              )->set_operation_tx_uncontrolled(
                                                  NEW zcl_bgpf_process_int_file( it_rap_bo_entity_key )
                                              )->save_for_execution( ).
    r_process_monitor_string = process_monitor->to_string( ).
  ENDMETHOD.
ENDCLASS.
