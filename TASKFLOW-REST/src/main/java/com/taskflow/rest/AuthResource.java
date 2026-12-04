
package com.taskflow.rest;

import com.taskflow.model.User;
import com.taskflow.service.AuthService;
import com.taskflow.service.AuthService.AuthResult;

import javax.json.Json;
import javax.json.JsonObject;
import javax.json.JsonObjectBuilder;
import javax.ws.rs.Consumes;
import javax.ws.rs.POST;
import javax.ws.rs.Path;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;

@Path("/auth")
@Consumes(MediaType.APPLICATION_JSON)
@Produces(MediaType.APPLICATION_JSON)
public class AuthResource {

    private final AuthService authService = new AuthService();

    @POST
    @Path("/register")
    public Response register(JsonObject request) {

        try {
            String username = request.getString("username", null);
            String email = request.getString("email", null);
            String password = request.getString("password", null);

            User user = authService.register(username, email, password);

            JsonObject response = Json.createObjectBuilder()
                    .add("message", "Account created successfully.")
                    .add("user", userJson(user))
                    .build();

            return Response.status(Response.Status.CREATED)
                    .entity(response)
                    .build();

        } catch (IllegalArgumentException e) {
            return errorResponse(Response.Status.BAD_REQUEST, e.getMessage());

        } catch (Exception e) {
            e.printStackTrace();
            return errorResponse(
                    Response.Status.INTERNAL_SERVER_ERROR,
                    "Unable to create account."
            );
        }
    }

    @POST
    @Path("/login")
    public Response login(JsonObject request) {

        try {
            String email = request.getString("email", null);
            String password = request.getString("password", null);

            AuthResult result = authService.login(email, password);

            JsonObject response = Json.createObjectBuilder()
                    .add("message", "Login successful.")
                    .add("token", result.getToken())
                    .add("user", userJson(result.getUser()))
                    .build();

            return Response.ok(response).build();

        } catch (IllegalArgumentException e) {
            return errorResponse(Response.Status.UNAUTHORIZED, e.getMessage());

        } catch (Exception e) {
            e.printStackTrace();
            return errorResponse(
                    Response.Status.INTERNAL_SERVER_ERROR,
                    "Unable to login."
            );
        }
    }

    private JsonObject userJson(User user) {

        return Json.createObjectBuilder()
                .add("id", user.getId())
                .add("username", user.getUsername())
                .add("email", user.getEmail())
                .build();
    }

    private Response errorResponse(
            Response.Status status,
            String message) {

        JsonObjectBuilder builder = Json.createObjectBuilder()
                .add("error", message == null ? "Request failed." : message);

        return Response.status(status)
                .entity(builder.build())
                .build();
    }
}
