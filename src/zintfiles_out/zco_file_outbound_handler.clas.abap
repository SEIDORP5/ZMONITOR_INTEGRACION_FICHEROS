class ZCO_FILE_OUTBOUND_HANDLER definition
  public
  inheriting from CL_PROXY_CLIENT
  create public .

public section.

  methods CONSTRUCTOR
    importing
      !DESTINATION type ref to IF_PROXY_DESTINATION optional
      !LOGICAL_PORT_NAME type PRX_LOGICAL_PORT_NAME optional
    preferred parameter LOGICAL_PORT_NAME
    raising
      CX_AI_SYSTEM_FAULT .
  methods EXECUTE
    importing
      !INPUT type ZFILE_OUTBOUND_REQUEST
    exporting
      !OUTPUT type ZFILE_OUTBOUND_RESPONSE
    raising
      CX_AI_SYSTEM_FAULT
      ZCX_STANDARD_MESSAGE_FAULT .
protected section.
private section.
ENDCLASS.



CLASS ZCO_FILE_OUTBOUND_HANDLER IMPLEMENTATION.


  method CONSTRUCTOR.

  super->constructor(
    class_name          = 'ZCO_FILE_OUTBOUND_HANDLER'
    logical_port_name   = logical_port_name
    destination         = destination
  ).

  endmethod.


  method EXECUTE.

  data(lt_parmbind) = value abap_parmbind_tab(
    ( name = 'INPUT' kind = '0' value = ref #( INPUT ) )
    ( name = 'OUTPUT' kind = '1' value = ref #( OUTPUT ) )
  ).
  if_proxy_client~execute(
    exporting
      method_name = 'EXECUTE'
    changing
      parmbind_tab = lt_parmbind
  ).

  endmethod.
ENDCLASS.
