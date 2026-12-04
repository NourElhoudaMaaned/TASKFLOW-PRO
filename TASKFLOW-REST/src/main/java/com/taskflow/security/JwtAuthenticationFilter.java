
package com.taskflow.security;

import javax.annotation.Priority;
import javax.ws.rs.Priorities;
import javax.ws.rs.container.ContainerRequestContext;
import javax.ws.rs.container.ContainerRequestFilter;
import javax.ws.rs.core.SecurityContext;
import javax.ws.rs.core.Response;
import javax.ws.rs.ext.Provider;
import java.io.IOException;
import java.security.Principal;

@JwtProtected
@Provider
@Priority(Priorities.AUTHENTICATION)
public class JwtAuthenticationFilter implements ContainerRequestFilter {

    @Override
    public void filter(ContainerRequestContext requestContext)
            throws IOException {

        String authorization =
                requestContext.getHeaderString("Authorization");

        if (authorization == null ||
                !authorization.startsWith("Bearer ")) {

            abortUnauthorized(
                    requestContext,
                    "Authentication token is required."
            );
            return;
        }

        String token = authorization.substring(7).trim();

        if (token.isEmpty() || !JwtUtil.validateToken(token)) {

            abortUnauthorized(
                    requestContext,
                    "Invalid or expired token."
            );
            return;
        }

        try {

            final int userId = JwtUtil.getUserIdFromToken(token);

            if (userId <= 0) {
                abortUnauthorized(
                        requestContext,
                        "Invalid user identity."
                );
                return;
            }

            final SecurityContext originalContext =
                    requestContext.getSecurityContext();

            SecurityContext authenticatedContext =
                    new SecurityContext() {

                        @Override
                        public Principal getUserPrincipal() {
                            return new Principal() {
                                @Override
                                public String getName() {
                                    return String.valueOf(userId);
                                }
                            };
                        }

                        @Override
                        public boolean isUserInRole(String role) {
                            return false;
                        }

                        @Override
                        public boolean isSecure() {
                            return originalContext.isSecure();
                        }

                        @Override
                        public String getAuthenticationScheme() {
                            return "Bearer";
                        }
                    };

            requestContext.setSecurityContext(authenticatedContext);

        } catch (Exception e) {

            abortUnauthorized(
                    requestContext,
                    "Invalid authentication token."
            );
        }
    }

    private void abortUnauthorized(
            ContainerRequestContext requestContext,
            String message) {

        requestContext.abortWith(
                Response.status(Response.Status.UNAUTHORIZED)
                        .entity("{\"error\":\"" + message + "\"}")
                        .type("application/json")
                        .build()
        );
    }
}
