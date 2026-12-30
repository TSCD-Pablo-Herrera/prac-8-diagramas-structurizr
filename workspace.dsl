workspace "Plataforma Empresarial DDD" "Modelo C4 (contexto y contenedores) con limites de confianza, seguridad/observabilidad y flujo de datos" {
      model {
            group "Limite de confianza: Usuarios" {
                  user = person "Analista de Negocio"
                  dataConsumer = person "Cientifico de Datos"
            }

            group "Limite de confianza: Plataforma (AWS)" {
                  system = softwareSystem "Plataforma Empresarial DDD" "Orquesta dominios de negocio, datos y analitica" {
                        ventas = container "Microservicio de Ventas" "Gestiona pedidos, facturacion y KPIs de ventas" "Spring Boot + PostgreSQL (AWS RDS)"
                        clientes = container "Microservicio de Clientes" "Gestiona la informacion de clientes y segmentacion" "Python Flask + DynamoDB"
                        inventario = container "Microservicio de Inventario" "Control de existencias y logistica" "Node.js + MongoDB Atlas"
                        datalake = container "Data Lake Empresarial" "Centraliza datos estructurados y no estructurados" "Amazon S3"
                        glue = container "AWS Glue ETL" "Procesa y transforma datos hacia el Data Lake" "AWS Glue"
                        redshift = container "Data Warehouse" "Consulta de datos agregados y modelados" "Amazon Redshift"
                        dashboard = container "Panel Analitico" "Visualiza metricas clave de negocio" "AWS QuickSight"
                        secrets = container "Gestion de Secretos" "Custodia credenciales de bases de datos y APIs, con rotacion" "AWS Secrets Manager"
                        observabilidad = container "Observabilidad" "Centraliza logs y metricas y lanza alarmas" "Amazon CloudWatch"

                        user -> dashboard "Consulta metricas empresariales"
                        ventas -> glue "Envia datos transaccionales"
                        clientes -> glue "Envia informacion de clientes"
                        inventario -> glue "Envia datos logisticos"
                        glue -> datalake "Carga datos transformados"
                        datalake -> redshift "Proporciona datasets para analitica"
                        dashboard -> redshift "Consulta datos agregados"
                        dataConsumer -> datalake "Consulta y analiza datos en el Data Lake"

                        ventas -> secrets "Obtiene credenciales de RDS" "HTTPS/IAM" "Seguridad"
                        clientes -> secrets "Obtiene credenciales de DynamoDB" "HTTPS/IAM" "Seguridad"
                        inventario -> secrets "Obtiene credenciales de MongoDB Atlas" "HTTPS/IAM" "Seguridad"
                        glue -> secrets "Obtiene credenciales de origen" "HTTPS/IAM" "Seguridad"
                        ventas -> observabilidad "Envia logs y metricas" "CloudWatch Agent" "Observabilidad"
                        clientes -> observabilidad "Envia logs y metricas" "CloudWatch Agent" "Observabilidad"
                        inventario -> observabilidad "Envia logs y metricas" "CloudWatch Agent" "Observabilidad"
                        glue -> observabilidad "Envia logs de ejecucion" "CloudWatch Logs" "Observabilidad"
                  }
            }

            group "Limite de confianza: Sistemas externos" {
                  externalERP = softwareSystem "ERP Externo" "Sistema fuente de pedidos"
                  externalCRM = softwareSystem "CRM Externo" "Sistema fuente de clientes"
            }

            user -> system "Gestiona dominios empresariales"
            system -> externalERP "Importa datos de ventas"
            system -> externalCRM "Sincroniza informacion de clientes"
            externalERP -> ventas "Sincroniza pedidos"
            externalCRM -> clientes "Sincroniza clientes"
      }

      views {
            properties {
                  "structurizr.groups" "true"
            }

            systemContext system "Contexto" {
                  include *
                  autolayout lr
            }

            container system "Contenedores" {
                  include *
                  exclude secrets observabilidad
                  autolayout lr
            }

            container system "SeguridadObservabilidad" "R2: relaciones de seguridad (secretos) y observabilidad (logs y metricas)" {
                  include ventas clientes inventario glue secrets observabilidad
                  autolayout lr
            }

            dynamic system "FlujoDatalake" "R3: flujo de datos hacia el Data Lake" {
                  ventas -> glue "Envia datos transaccionales"
                  clientes -> glue "Envia informacion de clientes"
                  inventario -> glue "Envia datos logisticos"
                  glue -> datalake "Carga datos transformados"
                  datalake -> redshift "Proporciona datasets para analitica"
                  dashboard -> redshift "Consulta datos agregados"
                  autolayout lr
            }

            styles {
                  element "Person" {
                        shape person
                        background #08427b
                        color #ffffff
                  }
                  element "Software System" {
                        background #1168bd
                        color #ffffff
                  }
                  element "Container" {
                        background #438dd5
                        color #ffffff
                  }
                  element "Group" {
                        color #cccccc
                        stroke #cccccc
                        strokeWidth 3
                  }
                  relationship "Seguridad" {
                        color #ff6b6b
                        thickness 3
                  }
                  relationship "Observabilidad" {
                        color #4cd964
                        thickness 3
                  }
            }
      }
}
