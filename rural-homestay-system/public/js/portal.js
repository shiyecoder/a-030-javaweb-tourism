/**
 * 前台门户公共脚本
 * 渲染顶部导航的用户区
 */
function renderPortalNav(activeKey) {
  const u = getUser();
  const ua = document.querySelector('.portal-header .user-area');
  if (!ua) return;
  if (u) {
    const avatar = u.avatar || '/images/default-avatar.svg';
    ua.innerHTML = `
      <a href="/profile.html" style="text-decoration:none;display:flex;align-items:center;gap:8px;">
        <img src="${avatar}" id="navAvatar">
        <span class="username">${u.real_name || u.username}</span>
      </a>
      <button class="btn-link" onclick="logout()">退出</button>
    `;
  } else {
    ua.innerHTML = `
      <a href="/login.html" class="btn-link">登录</a>
      <a href="/register.html" class="btn-link primary">注册</a>
    `;
  }
  // 高亮
  document.querySelectorAll('.portal-header nav a').forEach(a => a.classList.remove('active'));
  const map = { home:'/', list:'/homestay-list.html', order:'/my-order.html', profile:'/profile.html' };
  if (map[activeKey]) {
    const target = document.querySelector(`.portal-header nav a[href="${map[activeKey]}"]`);
    if (target) target.classList.add('active');
  }
}
