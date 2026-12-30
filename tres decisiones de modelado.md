# Tres decisiones de modelado

Práctica 8. Diagramas de contexto y contenedores con Structurizr. Las decisiones se refieren al modelo de `workspace.dsl`.

## 1. Persistencia dentro del contenedor de cada dominio

Cada microservicio es un único contenedor cuya tecnología incluye su base de datos:

| Contenedor | Tecnología |
|---|---|
| Microservicio de Ventas | Spring Boot + PostgreSQL (AWS RDS) |
| Microservicio de Clientes | Python Flask + DynamoDB |
| Microservicio de Inventario | Node.js + MongoDB Atlas |

**Motivo.** En DDD cada *bounded context* es dueño de sus datos. Con la base de datos dentro del contenedor, el diagrama no sugiere que otro componente acceda a ella directamente.

**Alternativa descartada.** Un contenedor de base de datos por dominio. Es más fiel al despliegue, pero añade tres cajas sin aportar información relevante a este nivel.

## 2. La capa analítica forma parte de la plataforma

Glue, el Data Lake (S3), Redshift y QuickSight son contenedores del sistema "Plataforma Empresarial DDD", no sistemas externos.

**Motivo.** Se ve que los datos operacionales solo llegan al análisis a través de Glue, y que quien usa el panel no toca los sistemas operacionales:

```
ventas, clientes, inventario -> glue -> datalake -> redshift
dashboard -> redshift
```

**Alternativa descartada.** Modelar la analítica como otro sistema. Ocultaría el flujo de datos que muestra la vista `FlujoDatalake`.

## 3. Un único modelo y varias vistas

Las relaciones se declaran al nivel de contenedor siempre que se conoce el contenedor concreto, y la vista de contexto las hereda. Por ejemplo, `dataConsumer -> datalake` aparece en el contexto como relación entre el científico de datos y la plataforma. Declararla además sobre el sistema, con la misma descripción, produce el error `already exists` al validar.

Solo se declaran sobre el sistema las tres relaciones del enunciado que no apuntan a un contenedor: `user -> system`, `system -> externalERP` y `system -> externalCRM`.

La seguridad (AWS Secrets Manager) y la observabilidad (Amazon CloudWatch) siguen el mismo criterio: son contenedores con relaciones etiquetadas (`Seguridad`, `Observabilidad`) y se muestran en una vista propia, `SeguridadObservabilidad`.

**Motivo.** El modelo es la única fuente de verdad y las vistas no pueden contradecirse entre sí.

**Alternativa descartada.** Añadir esas ocho relaciones a la vista principal de contenedores, que perdería legibilidad.
