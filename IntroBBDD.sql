-- Proyecto 4: SQL - Base de datos Airlines
-- Versión B: airplanes_data, airports_data, routes y segments.

-- Ejercicio 1: Vuelos con status 'On Time'
SELECT flight_id
FROM flights
WHERE status = 'On Time';


-- Ejercicio 2: Reservas con importe total superior a 1.000.000
SELECT *
FROM bookings
WHERE total_amount > 1000000;

-- El importe máximo existente en bookings es 915250.00.
-- Por tanto, esta consulta no devuelve filas, como es esperado.


-- Ejercicio 3: Modelos de avión disponibles
SELECT *
FROM airplanes_data;


-- Ejercicio 4: Vuelos operados por un Boeing 737
-- En esta versión el código del Boeing 737 es 7M7.
SELECT DISTINCT flights.flight_id
FROM flights
JOIN routes
  ON flights.route_no = routes.route_no
 AND flights.scheduled_departure <@ routes.validity
WHERE routes.airplane_code = '7M7';



-- Ejercicio 5: Tickets de pasajeros cuyo nombre contiene 'Irina'
SELECT *
FROM tickets
WHERE passenger_name ILIKE '%Irina%';


-- Ejercicio 6: Ciudades con más de un aeropuerto
-- Se muestra el nombre de la ciudad en inglés.
SELECT
    city ->> 'en' AS ciudad,
    COUNT(*) AS numero_aeropuertos
FROM airports_data
GROUP BY city ->> 'en'
HAVING COUNT(*) > 1
ORDER BY numero_aeropuertos DESC, ciudad;


-- Ejercicio 7: Número de vuelos por modelo de avión
SELECT
    routes.airplane_code,
    airplanes_data.model ->> 'en' AS modelo,
    COUNT(*) AS numero_vuelos
FROM flights
JOIN routes
  ON flights.route_no = routes.route_no
 AND flights.scheduled_departure <@ routes.validity
JOIN airplanes_data
  ON airplanes_data.airplane_code = routes.airplane_code
GROUP BY routes.airplane_code, airplanes_data.model ->> 'en'
ORDER BY numero_vuelos DESC;


-- Ejercicio 8: Reservas que contienen más de un ticket
SELECT
    book_ref,
    COUNT(*) AS numero_tickets
FROM tickets
GROUP BY book_ref
HAVING COUNT(*) > 1
ORDER BY numero_tickets DESC;


-- Ejercicio 9: Vuelos con retraso de salida superior a una hora
SELECT
    flight_id,
    scheduled_departure,
    actual_departure,
    actual_departure - scheduled_departure AS retraso
FROM flights
WHERE actual_departure IS NOT NULL
  AND actual_departure - scheduled_departure > INTERVAL '1 hour'
ORDER BY retraso DESC;


-- Ejercicio 10: Las 10 rutas con más vuelos
SELECT
    routes.departure_airport,
    routes.arrival_airport,
    COUNT(*) AS numero_vuelos
FROM flights
JOIN routes
  ON flights.route_no = routes.route_no
 AND flights.scheduled_departure <@ routes.validity
GROUP BY routes.departure_airport, routes.arrival_airport
ORDER BY numero_vuelos DESC
LIMIT 10;


-- Ejercicio 11: Pasajeros de un vuelo concreto
-- Se elige automáticamente un flight_id existente que tenga pasajeros.
SELECT
    tickets.passenger_name
FROM segments
JOIN tickets
  ON tickets.ticket_no = segments.ticket_no
WHERE segments.flight_id = (
    SELECT MIN(flight_id)
    FROM segments
)
ORDER BY tickets.passenger_name;


-- Ejercicio 12: Aeropuertos sin ningún vuelo de salida
SELECT
    airports_data.airport_code,
    airports_data.airport_name,
    airports_data.city ->> 'en' AS ciudad
FROM airports_data
WHERE NOT EXISTS (
    SELECT 1
    FROM flights
    JOIN routes
      ON flights.route_no = routes.route_no
     AND flights.scheduled_departure <@ routes.validity
    WHERE routes.departure_airport = airports_data.airport_code
)
ORDER BY airports_data.airport_code;
