
package com.taskflow.config;

import com.taskflow.rest.AuthResource;
import com.taskflow.rest.TaskResource;
import com.taskflow.rest.TestResource;
import com.taskflow.resource.PostgreSQLTestResource;
import com.taskflow.security.JwtAuthenticationFilter;

import javax.ws.rs.ApplicationPath;
import javax.ws.rs.core.Application;
import java.util.HashSet;
import java.util.Set;

@ApplicationPath("/api")
public class ApplicationConfig extends Application {

    @Override
    public Set<Class<?>> getClasses() {

        Set<Class<?>> resources = new HashSet<>();

        resources.add(AuthResource.class);
        resources.add(TaskResource.class);
        resources.add(TestResource.class);
        resources.add(PostgreSQLTestResource.class);
        resources.add(JwtAuthenticationFilter.class);

        return resources;
    }
}
