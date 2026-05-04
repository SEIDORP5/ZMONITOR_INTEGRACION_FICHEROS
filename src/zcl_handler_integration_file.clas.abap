CLASS zcl_handler_integration_file DEFINITION
  PUBLIC ABSTRACT
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF tys_process_response,
             status  TYPE ZR_IntegrationFile-IntegrationStatus,
             message TYPE ZR_IntegrationFile-IntegrationStatusMsg,
           END OF tys_process_response.

    METHODS constructor IMPORTING ix_integrationdata  TYPE ZR_IntegrationFile.
    METHODS process ABSTRACT     RETURNING VALUE(r_response) TYPE tys_process_response.

    CLASS-METHODS get_handler
      IMPORTING ix_integrationdata TYPE ZR_IntegrationFile
      RETURNING VALUE(ro_handler)  TYPE REF TO zcl_handler_integration_file
      RAISING   cx_sy_create_object_error.

  PROTECTED SECTION.
    DATA x_integrationdata TYPE ZR_IntegrationFile.
ENDCLASS.



CLASS ZCL_HANDLER_INTEGRATION_FILE IMPLEMENTATION.


  METHOD constructor.
    x_integrationdata = ix_integrationdata.
  ENDMETHOD.


  METHOD get_handler.
    DATA lo_handler TYPE REF TO object.

    DATA(class_name) = |ZCL_INT_FLOW_HANDLER_{ ix_integrationdata-IntegrationFlow }|.

    CREATE OBJECT lo_handler TYPE (class_name)
      EXPORTING
        ix_integrationdata = ix_integrationdata.

    RETURN CAST zcl_handler_integration_file( lo_handler ).
  ENDMETHOD.
ENDCLASS.
