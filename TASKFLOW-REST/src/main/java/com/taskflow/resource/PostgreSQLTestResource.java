
package com.taskflow.resource;

import com.taskflow.config.PostgreSQLConfig;

import javax.ws.rs.GET;
import javax.ws.rs.Path;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;
import javax.json.Json;
import javax.json.JsonObject;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

@Path("/postgresql")
public class PostgreSQLTestResource {

    @GET
    @Path("/test")
    @Produces(MediaType.APPLICATION_JSON)
    public Response testConnection() {

        try (
                Connection connection = PostgreSQLConfig.getConnection();
                Statement statement = connection.createStatement();
                ResultSet result = statement.executeQuery(
                        "SELECT version()"
                )
        ) {
            String version = "";

            if (result.next()) {
                version = result.getString(1);
            }

            JsonObject response = Json.createObjectBuilder()
                    .add("status", "SUCCESS")
                    .add("message", "PostgreSQL connected successfully!")
                    .add("database", "taskflow")
                    .add("version", version)
                    .build();

            return Response.ok(response).build();

        } catch (Exception e) {

            e.printStackTrace();

            JsonObject response = Json.createObjectBuilder()
                    .add("status", "ERROR")
                    .add("message", "PostgreSQL connection failed")
                    .add("error", e.getClass().getSimpleName())
                    .build();

            return Response.status(500)
                    .entity(response)
                    .build();
        }
    }
}
