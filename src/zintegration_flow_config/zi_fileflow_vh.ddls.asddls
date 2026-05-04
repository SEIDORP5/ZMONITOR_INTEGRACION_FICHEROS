@AbapCatalog.viewEnhancementCategory: [ #NONE ]

@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Domain VH'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity ZI_FileFlow_VH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(
                   p_domain_name : 'ZFILE_FLOW')

{
      @UI.hidden: true
  key domain_name                 as DomainName,

      @UI.hidden: true
  key value_position              as ValuePosition,

      @UI.hidden: true
  key language                    as Language,

      @ObjectModel.text.element: [ 'Description' ]
      @UI.textArrangement: #TEXT_FIRST
      value_low                   as Value,

      cast(text as abap.char(60)) as Description
}
