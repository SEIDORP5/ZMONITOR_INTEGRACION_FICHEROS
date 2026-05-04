CLASS lsc_zr_integrationfile DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
ENDCLASS.


CLASS lsc_zr_integrationfile IMPLEMENTATION.
  METHOD save_modified.
    DATA tl_int_files_to_process    TYPE zcl_integration_file=>tyt_integration_file_keys.
    DATA tl_change_integration_file TYPE TABLE FOR CHANGE ZR_IntegrationFile.

    " PROCESAR FICHERO
    TRY.
        " Se han de procesar los registros nuevos y los que se quieran reprocesar
        tl_int_files_to_process = CORRESPONDING #( create-integrationfile ).
        tl_int_files_to_process = CORRESPONDING #( BASE ( tl_int_files_to_process ) zbp_r_integration_file=>mt_int_files_to_reprocess ).

        DATA(bgpf_monitor_string) = zcl_bgpf_process_int_file=>run_via_bgpf_uncontrolled(
                                        it_rap_bo_entity_key = tl_int_files_to_process ).

        " Persistimos el monitor del bgPF
        tl_change_integration_file = CORRESPONDING #( tl_int_files_to_process MAPPING bgPFMonitor = DEFAULT bgpf_monitor_string
                                                                                        %control = DEFAULT VALUE #(
                                                                                            bgPFMonitor = if_abap_behv=>mk-on ) ).
        UPDATE zaint_file FROM TABLE @tl_change_integration_file INDICATORS SET STRUCTURE %control MAPPING FROM ENTITY.
      CATCH cx_bgmc.
        " handle exception
    ENDTRY.

    " EVENTO FIN BGPF
    RAISE ENTITY EVENT ZR_IntegrationFile~bgPFFinished
          FROM VALUE #( FOR updated_register IN update-integrationfile WHERE ( %control-IntegrationStatus = if_abap_behv=>mk-on )
                        ( CORRESPONDING #( updated_register ) ) ).
  ENDMETHOD.
ENDCLASS.


CLASS lhc_zr_integrationfile DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
              IMPORTING
                 REQUEST requested_authorizations FOR IntegrationFile
              RESULT result.
    METHODS Reprocess FOR MODIFY
      IMPORTING keys FOR ACTION IntegrationFile~Reprocess.
    METHODS DetBase64ToHexFileContent FOR DETERMINE ON MODIFY
      IMPORTING keys FOR IntegrationFile~DetBase64ToHexFileContent.
    METHODS DetInitialValues FOR DETERMINE ON SAVE
      IMPORTING keys FOR IntegrationFile~DetInitialValues.
    METHODS ValIntegrationFlowExists FOR VALIDATE ON SAVE
      IMPORTING keys FOR IntegrationFile~ValIntegrationFlowExists.
ENDCLASS.


CLASS lhc_zr_integrationfile IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD Reprocess.
    zbp_r_integration_file=>mt_int_files_to_reprocess = CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD DetBase64ToHexFileContent.
    READ ENTITIES OF ZR_IntegrationFile IN LOCAL MODE
         ENTITY IntegrationFile
         FIELDS ( FileContentBase64 )
         WITH CORRESPONDING #( keys )
         RESULT DATA(tl_read_integration_file).

    MODIFY ENTITIES OF ZR_IntegrationFile IN LOCAL MODE
           ENTITY IntegrationFile
           UPDATE
           FIELDS ( FileContent )
           WITH VALUE #(
               FOR integration_file IN tl_read_integration_file
               ( %tky        = integration_file-%tky
                 FileContent = zcl_decodificaciones=>base64_to_hexadecimal( integration_file-FileContentBase64 ) ) )
           REPORTED DATA(modify_reported).

    reported = CORRESPONDING #( DEEP modify_reported ).
  ENDMETHOD.

  METHOD DetInitialValues.
    READ ENTITIES OF ZR_IntegrationFile IN LOCAL MODE
         ENTITY IntegrationFile
         FIELDS ( IntegrationFlow )
         WITH CORRESPONDING #( keys )
         RESULT DATA(tl_read_integration_file).

    SELECT FROM ZI_IntegrationFlowConfig WITH
      PRIVILEGED ACCESS
      FIELDS DISTINCT IntegrationFlow, Description, MimeType, FileFlow
      FOR ALL ENTRIES IN @tl_read_integration_file
      WHERE IntegrationFlow = @tl_read_integration_file-IntegrationFlow
      INTO TABLE @DATA(tl_config).

    MODIFY ENTITIES OF ZR_IntegrationFile IN LOCAL MODE
           ENTITY IntegrationFile
           UPDATE FIELDS ( MimeType FileFlow )
           WITH VALUE #( FOR integration_file IN tl_read_integration_file
                         LET config = VALUE #( tl_config[ IntegrationFlow = integration_file-IntegrationFlow ] OPTIONAL )
                         IN
                             ( %tky     = integration_file-%tky
                               MimeType = config-MimeType
                               FileFlow = config-FileFlow ) )
                 " TODO: variable is assigned but never used (ABAP cleaner)
           FAILED DATA(failed)
           REPORTED DATA(modify_reported).

    reported = CORRESPONDING #( DEEP modify_reported ).
  ENDMETHOD.

  METHOD ValIntegrationFlowExists.
    READ ENTITIES OF ZR_IntegrationFile IN LOCAL MODE
         ENTITY IntegrationFile
         FIELDS ( IntegrationFlow )
         WITH CORRESPONDING #( keys )
         RESULT DATA(tl_read_integration_file).

    SELECT FROM @tl_read_integration_file AS IntegrationFile
      FIELDS uuid,
             %is_draft       AS is_draft,
             IntegrationFlow
      WHERE NOT EXISTS ( SELECT FROM ZI_IntegrationFlowConfig WITH
                           PRIVILEGED ACCESS
                           FIELDS IntegrationFlow
                           WHERE IntegrationFlow = IntegrationFile~IntegrationFlow )
      INTO TABLE @DATA(tl_integration_flow_not_exists).

    failed-integrationfile = CORRESPONDING #( tl_integration_flow_not_exists MAPPING %is_draft = is_draft ).
    reported-integrationfile = VALUE #( FOR integration_flow IN tl_integration_flow_not_exists
                                        ( %is_draft = integration_flow-is_draft
                                          uuid      = integration_flow-uuid
                                          %msg      = new_message( id       = 'ZMC_MONITOR_INT_FILE'
                                                                   number   = '001'
                                                                   severity = ms-error
                                                                   v1       = integration_flow-IntegrationFlow ) ) ).
  ENDMETHOD.
ENDCLASS.
