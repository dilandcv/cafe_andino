# Contexto del negocio: Café Andino

## Empresa

Café Andino es una empresa ficticia dedicada a la
comercialización de productos de cafetería.

## Tiendas físicas

- Bogotá.
- Medellín.
- Cali.

## Canal digital

La empresa cuenta con una tienda online que registra
sus pedidos mediante archivos JSON.

## Productos

| Producto       | Precio COP |
|----------------|------------|
| Café americano | 6500       |
| Capuchino      | 9000       |
| Croissant      | 8000       |

## Fuentes de datos

- Ventas de tiendas físicas: archivos CSV.
- Pedidos online: archivos JSON.
- Maestro de clientes: archivo CSV.

## Necesidades del negocio

- Separar los datos por capas.
- Automatizar la carga de información.
- Evitar registros duplicados.
- Generar resúmenes diarios.
- Optimizar consultas y controlar costos.
- Proteger la información de los clientes.
- Contar con agentes que apoyen la operación.

## Plataforma tecnológica

Snowflake será utilizado como plataforma de datos.
Python será utilizado para desarrollar los agentes.

Todos los datos utilizados son ficticios.

## Pedidos y acceso

- Cada pedido online tiene una versión vigente y puede contener varios ítems.
  Una versión corregida sustituye el detalle anterior del mismo identificador.
- Los pedidos sin productos se registran aparte. Para una ciudad ausente se
  consulta el maestro de clientes por identificador.
- La regla de R_ANALISIS en clientes y detalle de pedidos usa la ciudad de la
  fila. El analista puede consultar Bogotá con independencia de su ubicación.
- ANALYTICS ofrece agregados para reportes. El acceso a datos de clientes y
  detalle de pedidos se controla en STAGING.
