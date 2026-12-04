
package com.taskflow.soap;

import javax.jws.WebMethod;
import javax.jws.WebParam;
import javax.jws.WebService;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

@WebService(
        serviceName = "TaskSoapService",
        portName = "TaskSoapPort",
        targetNamespace = "http://soap.taskflow.com/"
)
public class TaskSoapService {

    @WebMethod(operationName = "calculateDaysRemaining")
    public long calculateDaysRemaining(
            @WebParam(name = "dueDate") String dueDate) {

        if (dueDate == null || dueDate.trim().isEmpty()) {
            throw new IllegalArgumentException("Due date is required.");
        }

        try {
            LocalDate deadline = LocalDate.parse(dueDate);
            LocalDate today = LocalDate.now();

            return ChronoUnit.DAYS.between(today, deadline);

        } catch (Exception e) {
            throw new IllegalArgumentException(
                    "Invalid date format. Expected yyyy-MM-dd."
            );
        }
    }

    @WebMethod(operationName = "calculateUrgency")
    public String calculateUrgency(
            @WebParam(name = "dueDate") String dueDate,
            @WebParam(name = "priority") String priority) {

        if (dueDate == null || dueDate.trim().isEmpty()) {
            throw new IllegalArgumentException("Due date is required.");
        }

        if (priority == null || priority.trim().isEmpty()) {
            throw new IllegalArgumentException("Priority is required.");
        }

        try {
            LocalDate deadline = LocalDate.parse(dueDate);
            LocalDate today = LocalDate.now();

            long daysRemaining =
                    ChronoUnit.DAYS.between(today, deadline);

            String normalizedPriority =
                    priority.trim().toUpperCase();

            if (!normalizedPriority.equals("HIGH")
                    && !normalizedPriority.equals("MEDIUM")
                    && !normalizedPriority.equals("LOW")) {

                throw new IllegalArgumentException(
                        "Priority must be HIGH, MEDIUM or LOW."
                );
            }

            if (daysRemaining < 0) {
                return "OVERDUE";
            }

            if (daysRemaining == 0) {
                return "CRITICAL";
            }

            if (daysRemaining <= 2
                    || (daysRemaining <= 5
                    && normalizedPriority.equals("HIGH"))) {
                return "URGENT";
            }

            if (daysRemaining <= 7
                    || normalizedPriority.equals("HIGH")) {
                return "HIGH";
            }

            if (normalizedPriority.equals("MEDIUM")) {
                return "MEDIUM";
            }

            return "LOW";

        } catch (java.time.format.DateTimeParseException e) {
            throw new IllegalArgumentException(
                    "Invalid date format. Expected yyyy-MM-dd."
            );
        }
    }
}
