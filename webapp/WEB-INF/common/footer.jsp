<%--
    公共布局尾部：闭合 nav.jsp 打开的布局，并加载页面脚本
    使用方式：<%@ include file="/WEB-INF/common/footer.jsp" %>
--%>
        </main>
    </div>
</div>

<script>
function toggleSidebar() {
    var sidebar = document.getElementById('sidebar');
    if (sidebar) {
        sidebar.classList.toggle('open');
    }
}

// 点击内容区收起移动端侧边栏
document.addEventListener('click', function (e) {
    var sidebar = document.getElementById('sidebar');
    if (!sidebar || !sidebar.classList.contains('open')) {
        return;
    }
    if (!sidebar.contains(e.target) && !e.target.closest('.menu-btn')) {
        sidebar.classList.remove('open');
    }
});
</script>
</body>
</html>
