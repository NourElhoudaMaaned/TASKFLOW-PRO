
package com.taskflow.rest;

import com.taskflow.model.Task;
import com.taskflow.service.TaskService;
import com.taskflow.security.JwtProtected;

import javax.json.Json;
import javax.json.JsonObject;
import javax.ws.rs.GET;
import javax.ws.rs.POST;
import javax.ws.rs.PUT;
import javax.ws.rs.DELETE;
import javax.ws.rs.Path;
import javax.ws.rs.PathParam;
import javax.ws.rs.Consumes;
import javax.ws.rs.Produces;
import javax.ws.rs.core.Context;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;
import javax.ws.rs.core.SecurityContext;

import java.sql.SQLException;
import java.util.List;

@Path("/tasks")
@JwtProtected
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class TaskResource {

    private final TaskService taskService = new TaskService();

    @Context
    private SecurityContext securityContext;

    private int getAuthenticatedUserId() {
        if (securityContext == null ||
                securityContext.getUserPrincipal() == null) {
            throw new IllegalStateException(
                    "Authenticated user is missing."
            );
        }

        return Integer.parseInt(
                securityContext.getUserPrincipal().getName()
        );
    }

    // CREATE TASK
    @POST
    public Response createTask(Task task) {
        try {
            Task createdTask = taskService.createTask(
                    task,
                    getAuthenticatedUserId()
            );

            return Response.status(Response.Status.CREATED)
                    .entity(createdTask)
                    .build();

        } catch (IllegalArgumentException e) {
            return errorResponse(
                    Response.Status.BAD_REQUEST, e.getMessage()
            );
        } catch (SQLException e) {
            e.printStackTrace();
            return errorResponse(
                    Response.Status.INTERNAL_SERVER_ERROR,
                    "Database error"
            );
        }
    }

    // GET ALL TASKS
    @GET
    public Response getAllTasks() {
        try {
            List<Task> tasks = taskService.getAllTasks(
                    getAuthenticatedUserId()
            );

            return Response.ok(tasks).build();

        } catch (SQLException e) {
            e.printStackTrace();
            return errorResponse(
                    Response.Status.INTERNAL_SERVER_ERROR,
                    "Could not retrieve tasks"
            );
        }
    }

    // GET TASK BY ID
    @GET
    @Path("/{id}")
    public Response getTaskById(@PathParam("id") int id) {
        try {
            Task task = taskService.getTaskById(
                    id,
                    getAuthenticatedUserId()
            );

            if (task == null) {
                return errorResponse(
                        Response.Status.NOT_FOUND, "Task not found"
                );
            }

            return Response.ok(task).build();

        } catch (IllegalArgumentException e) {
            return errorResponse(
                    Response.Status.BAD_REQUEST, e.getMessage()
            );
        } catch (SQLException e) {
            e.printStackTrace();
            return errorResponse(
                    Response.Status.INTERNAL_SERVER_ERROR,
                    "Could not retrieve task"
            );
        }
    }

    // UPDATE TASK
    @PUT
    @Path("/{id}")
    public Response updateTask(
            @PathParam("id") int id, Task task) {
        try {
            int userId = getAuthenticatedUserId();

            boolean updated = taskService.updateTask(
                    id, task, userId
            );

            if (!updated) {
                return errorResponse(
                        Response.Status.NOT_FOUND, "Task not found"
                );
            }

            Task updatedTask = taskService.getTaskById(id, userId);

            return Response.ok(updatedTask).build();

        } catch (IllegalArgumentException e) {
            return errorResponse(
                    Response.Status.BAD_REQUEST, e.getMessage()
            );
        } catch (SQLException e) {
            e.printStackTrace();
            return errorResponse(
                    Response.Status.INTERNAL_SERVER_ERROR,
                    "Could not update task"
            );
        }
    }

    // DELETE TASK
    @DELETE
    @Path("/{id}")
    public Response deleteTask(@PathParam("id") int id) {
        try {
            boolean deleted = taskService.deleteTask(
                    id,
                    getAuthenticatedUserId()
            );

            if (!deleted) {
                return errorResponse(
                        Response.Status.NOT_FOUND, "Task not found"
                );
            }

            JsonObject success = Json.createObjectBuilder()
                    .add("status", "SUCCESS")
                    .add("message", "Task deleted successfully")
                    .build();

            return Response.ok(success).build();

        } catch (IllegalArgumentException e) {
            return errorResponse(
                    Response.Status.BAD_REQUEST, e.getMessage()
            );
        } catch (SQLException e) {
            e.printStackTrace();
            return errorResponse(
                    Response.Status.INTERNAL_SERVER_ERROR,
                    "Could not delete task"
            );
        }
    }

    private Response errorResponse(
            Response.Status status, String message) {

        JsonObject error = Json.createObjectBuilder()
                .add("status", "ERROR")
                .add("message", message)
                .build();

        return Response.status(status)
                .entity(error)
                .build();
    }
}
