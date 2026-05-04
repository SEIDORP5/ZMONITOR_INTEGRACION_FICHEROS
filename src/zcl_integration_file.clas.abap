CLASS zcl_integration_file DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES tyt_integration_file_keys   TYPE TABLE FOR KEY OF ZR_IntegrationFile.
    TYPES tyt_integration_file_tky    TYPE TABLE FOR PERMISSIONS KEY ZR_IntegrationFile.
    TYPES tys_integration_file_tky    TYPE STRUCTURE FOR PERMISSIONS KEY ZR_IntegrationFile.
    TYPES tyt_integration_file        TYPE ZR_IntegrationFile.
    TYPES tyt_create_integration_file TYPE TABLE FOR CREATE ZR_IntegrationFile.
    TYPES tys_create_integration_file TYPE STRUCTURE FOR CREATE ZR_IntegrationFile.

    TYPES: BEGIN OF tys_create_int_file_response,
             tky             TYPE tys_integration_file_tky,
             message_t100key TYPE scx_t100key,
             message_text    TYPE string,
           END OF tys_create_int_file_response.

    TYPES tyt_create_int_file_response TYPE TABLE OF tys_create_int_file_response WITH EMPTY KEY.

    CONSTANTS: BEGIN OF integration_status,
                 success TYPE ZR_IntegrationFile-IntegrationStatus VALUE '1',
                 error   TYPE ZR_IntegrationFile-IntegrationStatus VALUE '2',
               END OF integration_status.

    CLASS-METHODS create_integration_file IMPORTING it_create_integration_file TYPE tyt_create_integration_file
                                          RETURNING VALUE(r_response)          TYPE tyt_create_int_file_response.
ENDCLASS.



CLASS ZCL_INTEGRATION_FILE IMPLEMENTATION.


  METHOD create_integration_file.
    DATA(tl_create_integration_file) = it_create_integration_file.

    MODIFY ENTITIES OF ZR_IntegrationFile
           ENTITY IntegrationFile
           CREATE
           AUTO FILL CID
           SET FIELDS
           WITH tl_create_integration_file
           " TODO: variable is assigned but never used (ABAP cleaner)
           MAPPED DATA(create_mapped)
           REPORTED DATA(create_reported)
           " TODO: variable is assigned but never used (ABAP cleaner)
           FAILED DATA(create_failed).

    LOOP AT create_reported-integrationfile ASSIGNING FIELD-SYMBOL(<create_reported>).
      APPEND INITIAL LINE TO r_response ASSIGNING FIELD-SYMBOL(<response>).
      <response>-tky             = CORRESPONDING #( <create_reported>-%tky ).
      <response>-message_t100key = <create_reported>-%msg->if_t100_message~t100key.
      <response>-message_text    = <create_reported>-%msg->if_message~get_longtext( ).
    ENDLOOP.

    READ ENTITIES OF ZR_IntegrationFile
         ENTITY IntegrationFile
         FIELDS ( uuid )
         WITH CORRESPONDING #( tl_create_integration_file )
         " TODO: variable is assigned but never used (ABAP cleaner)
         RESULT DATA(tl_read_integration_file)
         REPORTED DATA(read_reported)
         " TODO: variable is assigned but never used (ABAP cleaner)
         FAILED DATA(read_failed).

    LOOP AT read_reported-integrationfile ASSIGNING FIELD-SYMBOL(<read_reported>).
      APPEND INITIAL LINE TO r_response ASSIGNING <response>.
      <response>-tky             = CORRESPONDING #( <read_reported>-%tky ).
      <response>-message_t100key = <read_reported>-%msg->if_t100_message~t100key.
      <response>-message_text    = <read_reported>-%msg->if_message~get_longtext( ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
