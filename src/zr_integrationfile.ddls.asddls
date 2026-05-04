@AccessControl.authorizationCheck: #MANDATORY

@EndUserText.label: '###GENERATED Core Data Service Entity'

@Metadata.allowExtensions: true

@ObjectModel.sapObjectNodeType.name: 'ZIntegrationFiles'

define root view entity ZR_IntegrationFile
  as select from zaint_file as IntegrationFile

  association to ZI_IntegrationFlowConfig as _Config   on _Config.IntegrationFlow = $projection.IntegrationFlow
  association to ZR_Domain_VH             as _DomainVH on 1 = 1

{
  key uuid                                                                                                              as UUID,

      @EndUserText.label: 'Flujo Integración'
      integration_flow                                                                                                  as IntegrationFlow,

      @EndUserText.label: 'Estado'
      integration_status                                                                                                as IntegrationStatus,

      _DomainVH(p_domain : 'ZINTEGRATION_FILE_STATUS')[Value = $projection.IntegrationStatus].Description               as IntegrationStatusDescription,

      case integration_status
      when '1' then 3
      when '2' then 1 end                                                                                               as IntegrationStatusCriticality,

      @EndUserText.label: 'Mensaje'
      integration_status_msg                                                                                            as IntegrationStatusMsg,

      @EndUserText.label: 'Mensaje procesamiento fichero'
      file_process_status_msg                                                                                           as FileProcessStatusMsg,

      @EndUserText.label: 'Fichero'
      @Semantics.largeObject: { mimeType: 'MimeType', fileName: 'FileName', contentDispositionPreference: #INLINE }
      file_content                                                                                                      as FileContent,

      @EndUserText.label: 'Nombre Fichero'
      file_name                                                                                                         as FileName,

      mime_type                                                                                                         as MimeType,

      @EndUserText.label: 'Fecha fichero'
      file_date                                                                                                         as FileDate,

      @EndUserText.label: 'Entrada / Salida'
      file_flow                                                                                                         as FileFlow,

      @EndUserText.label: 'Extensión del fichero'
      file_extension                                                                                                    as FileExtension,

      @EndUserText.label: 'Carpeta origen'
      source_folder                                                                                                     as SourceFolder,

      @EndUserText.label: 'Campo libre 1'
      custom_field_1                                                                                                    as CustomField1,

      @EndUserText.label: 'Campo libre 2'
      custom_field_2                                                                                                    as CustomField2,

      @EndUserText.label: 'Entorno'
      environment                                                                                                       as Environment,

      @EndUserText.label: 'Contenido Fichero Base 64'
      file_content_base_64                                                                                              as FileContentBase64,

      @EndUserText.label: 'Inicio Procesamiento'
      file_process_start_time                                                                                           as FileProcessStartTime,

      @EndUserText.label: 'Fin Procesamiento'
      file_process_end_time                                                                                             as FileProcessEndTime,

      @EndUserText.label: 'Tiempo Procesamiento'
      file_process_time                                                                                                 as FileProcessTime,

      @EndUserText.label: 'Tiempo Procesamiento'
      concat(substring(file_process_time, 1, 2), concat(':', concat(substring(file_process_time, 3, 2), concat(':', substring(file_process_time, 5, 2)))))
                                                                                                                        as FileProcessTimeFormatted,
//      cast( file_process_time as abap.char(6) )                                                                                   as FileProcessTime,
//      file_process_time                                                                                                 as FileProcessTime,

      bgpf_monitor                                                                                                      as bgPFMonitor,

      @Semantics.user.createdBy: true
      created_by                                                                                                        as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at                                                                                                        as CreatedAt,

      @Semantics.user.lastChangedBy: true
      last_changed_by                                                                                                   as LastChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at                                                                                                   as LastChangedAt,

      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by                                                                                             as LocalLastChangedBy,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at                                                                                             as LocalLastChangedAt,
      
      _Config
}
