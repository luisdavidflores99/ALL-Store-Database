# ALL Store - Base de Datos para E-commerce

Este repositorio contiene el diseño y la implementación SQL de la base de datos para "ALL Store", una tienda en línea multisectorial.

El objetivo principal del proyecto fue diseñar una arquitectura de datos que garantice la integridad transaccional y la eficiencia de las consultas, simulando un entorno de producción real.

## Tecnologías Utilizadas
* **Motor:** MySQL
* **Lenguaje:** SQL Avanzado (Stored Procedures, Transacciones, Window Functions)
* **Modelado:** Diagramas ER y Relacionales (Draw.io)

## Puntos Clave del Desarrollo
En lugar de limitarme a un CRUD básico, este sistema implementa lógica de backend para proteger los datos del negocio:

1. **Integridad Transaccional (ACID):**
   Implementación de bloques START TRANSACTION / COMMIT / ROLLBACK. Esto asegura que si falla un pago, el inventario no se descuente erróneamente, manteniendo la consistencia del sistema.

2. **Normalización:**
   El esquema está optimizado hasta la 3ra Forma Normal (3FN) para eliminar redundancias y mejorar la escalabilidad.

3. **Consultas Analíticas:**
   Desarrollo de queries complejas utilizando RANK(), CTEs y JOINS para la generación de reportes de negocio (ej. análisis de ventas por categoría y segmentación de clientes).

## Estructura del Repositorio
* **script_base_datos_ecommerce.sql**: Script principal. Contiene el DDL (creación de tablas), la carga de datos de prueba (Seed Data) y las pruebas de transacciones.
* **diagrama_modelo_relacional.drawio**: Diagrama técnico con la estructura de Tablas, PKs y FKs.
* **diagrama_entidad_relacion.drawio**: Diseño conceptual de las entidades.
* **Descripcion del proyecto.docx**: Documentación detallada de las reglas de negocio.
* **presentacion_proyecto.pdf**: Presentación ejecutiva del proyecto.

## Instrucciones de Ejecución
1. Descargar el archivo "script_base_datos_ecommerce.sql".
2. Importarlo en cualquier cliente SQL (MySQL Workbench, DBeaver).
3. Ejecutar el script completo para generar la base de datos "Tienda_Onliness" y cargar los datos de prueba.

---
**Autor:** Luis David Flores
Proyecto desarrollado como parte del tecnólogo en Inteligencia Artificial (ITLA).
