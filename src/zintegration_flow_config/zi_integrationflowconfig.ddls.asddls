@AccessControl.authorizationCheck: #MANDATORY

@EndUserText.label: 'Configuración Flujo Integración'

@Metadata.allowExtensions: true

define view entity ZI_IntegrationFlowConfig
  as select from zaint_flow_conf

  association to parent ZI_IntegrationFlowConf_S as _Singleton on $projection.SingletonID = _Singleton.SingletonID

{
      @EndUserText.label: 'Flujo Integración'
  key integration_flow as IntegrationFlow,

      @EndUserText.label: 'Descripción'
      description      as Description,

      @EndUserText.label: 'Tipo Fichero'
      mime_type        as MimeType,

      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_FileFlow_VH', element: 'Value' },
                                            useForValidation: true } ]
      file_flow        as FileFlow,

      @Consumption.hidden: true
      1                as SingletonID,

      _Singleton
}
