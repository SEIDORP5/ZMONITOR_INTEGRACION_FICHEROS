@AccessControl.authorizationCheck: #MANDATORY

@EndUserText.label: 'Fichero Integración'

@Metadata.allowExtensions: true

@ObjectModel.sapObjectNodeType.name: 'ZIntegrationFiles'

define root view entity ZC_IntegrationFile
  provider contract transactional_query
  as projection on ZR_IntegrationFile

{
  key     UUID,

          @ObjectModel.text.element: [ 'IntegrationFlowDescription' ]
          IntegrationFlow,

          _Config.Description           as IntegrationFlowDescription,

          @ObjectModel.text.element: [ 'IntegrationStatusDescription' ]
          IntegrationStatus,

          IntegrationStatusDescription,
          IntegrationStatusCriticality,
          IntegrationStatusMsg,
          FileProcessStatusMsg,
          FileName,
          FileDate,
          FileFlow,
          FileExtension,
          SourceFolder,
          CustomField1,
          CustomField2,
          Environment,
          FileContentBase64,
          FileContent,
          MimeType,

          FileProcessStartTime,
          FileProcessEndTime,
          FileProcessTime,
          FileProcessTimeFormatted,

          bgPFMonitor,

          @EndUserText.label: 'Estado Procesamiento'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_VE_BGPF_STATUS'
  virtual bgPFStatus : abap.char(50),

          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_VE_BGPF_STATUS'
  virtual bgPFStatusCriticality : abap.int4,

          @Semantics.user.createdBy: true
          CreatedBy,

          @Semantics.systemDateTime.createdAt: true
          CreatedAt,

          @Semantics.user.lastChangedBy: true
          LastChangedBy,

          @Semantics.systemDateTime.lastChangedAt: true
          LastChangedAt,

          @Semantics.user.localInstanceLastChangedBy: true
          LocalLastChangedBy,

          @Semantics.systemDateTime.localInstanceLastChangedAt: true
          LocalLastChangedAt
}
