<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Categories - ShopNow Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <%@ include file="/WEB-INF/jspf/header.jspf" %>

    <main class="sn-main">
        <div class="container">
            <h1 style="color: var(--sn-navy); margin-bottom: 16px;">Manage Categories</h1>
            <%@ include file="/WEB-INF/jspf/admin-nav.jspf" %>

            <c:if test="${param.success == 'created'}">
                <div class="alert alert-success">Category added successfully.</div>
            </c:if>
            <c:if test="${param.success == 'updated'}">
                <div class="alert alert-success">Category updated successfully.</div>
            </c:if>
            <c:if test="${param.success == 'deleted'}">
                <div class="alert alert-info">Category deleted successfully.</div>
            </c:if>
            <c:if test="${param.error == 'duplicate'}">
                <div class="alert alert-danger">A category with that name already exists.</div>
            </c:if>
            <c:if test="${param.error == 'invalid'}">
                <div class="alert alert-danger">Please enter a valid category name.</div>
            </c:if>
            <c:if test="${param.error == 'hasProducts'}">
                <div class="alert alert-danger">Cannot delete this category because it currently contains products.</div>
            </c:if>

            <div class="profile-grid">
                <!-- Add Category Form -->
                <div class="surface-card" style="align-self: start;">
                    <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 14px;">Add New Category</h2>
                    <form action="${pageContext.request.contextPath}/admin" method="post">
                        <input type="hidden" name="action" value="createCategory">
                        <div class="form-group">
                            <label for="newCatName" class="form-label">Category Name</label>
                            <input type="text" id="newCatName" name="categoryName" class="form-control"
                                   placeholder="e.g. Sports &amp; Fitness" required>
                        </div>
                        <div class="form-group">
                            <label for="newCatDesc" class="form-label">Description</label>
                            <textarea id="newCatDesc" name="description" rows="3" class="form-control"
                                      placeholder="Short category summary"></textarea>
                        </div>
                        <button type="submit" class="btn btn-primary">Add Category</button>
                    </form>
                </div>

                <!-- Existing Categories -->
                <div class="surface-card">
                    <h2 style="font-size: 1.15rem; color: var(--sn-navy); margin-bottom: 14px;">
                        All Categories (<c:out value="${categories.size()}"/>)
                    </h2>
                    <div class="table-responsive">
                        <table class="sn-table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Edit Category</th>
                                    <th>Delete</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="cat" items="${categories}">
                                    <tr>
                                        <td>#<c:out value="${cat.categoryId}"/></td>
                                        <td>
                                            <form action="${pageContext.request.contextPath}/admin" method="post"
                                                  style="display: flex; flex-direction: column; gap: 6px;">
                                                <input type="hidden" name="action" value="updateCategory">
                                                <input type="hidden" name="categoryId" value="${cat.categoryId}">
                                                <input type="text" name="categoryName" class="form-control"
                                                       value="<c:out value='${cat.categoryName}'/>" required>
                                                <div style="display: flex; gap: 6px;">
                                                    <input type="text" name="description" class="form-control"
                                                           value="<c:out value='${cat.description}'/>"
                                                           placeholder="Description">
                                                    <button type="submit" class="btn btn-secondary btn-sm">Save</button>
                                                </div>
                                            </form>
                                        </td>
                                        <td>
                                            <form action="${pageContext.request.contextPath}/admin" method="post"
                                                  class="confirm-delete-form"
                                                  data-confirm="Delete category '${cat.categoryName}'?">
                                                <input type="hidden" name="action" value="deleteCategory">
                                                <input type="hidden" name="categoryId" value="${cat.categoryId}">
                                                <button type="submit" class="btn btn-danger btn-sm">Delete</button>
                                            </form>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/jspf/footer.jspf" %>
</body>
</html>
