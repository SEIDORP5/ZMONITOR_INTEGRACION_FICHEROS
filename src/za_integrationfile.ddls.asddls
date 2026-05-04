@AbapCatalog.viewEnhancementCategory: [ #NONE ]

@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'API Integración Ficheros'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define root view entity ZA_IntegrationFile
  as projection on ZR_IntegrationFile

{
  key UUID,

      IntegrationFlow,
      FileName,
      FileDate,
      FileExtension,
      SourceFolder,
      CustomField1,
      CustomField2,
      Environment,
      FileContentBase64
}
