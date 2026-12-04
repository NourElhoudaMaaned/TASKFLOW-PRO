package com.taskflow.rest;

import javax.ws.rs.GET;
import javax.ws.rs.Path;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;
import javax.json.Json;
import javax.json.JsonObject;

@Path("/test")
public class TestResource {

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public JsonObject test() {

        return Json.createObjectBuilder()
                .add("project", "TASKFLOW PRO")
                .add("message", "REST API is working!")
                .add("status", "SUCCESS")
                .build();
    }
}