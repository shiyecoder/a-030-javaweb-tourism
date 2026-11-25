/**
 * 后台公共脚本：
 * - 鉴权守卫
 * - 渲染侧边栏（按角色动态获取菜单）
 * - 渲染顶部用户区
 */
function ensureAdmin() {
  const u = getUser();
  if (!getToken() || !u) { location.href = 'login.html'; return false; }
  if (!['superadmin','admin','staff'].includes(u.role_code)) { toast('无权限','error'); setTimeout(()=>location.href='login.html', 600); return false; }
  return true;
}

async function renderAdminLayout(activePath) {
  if (!ensureAdmin()) return;
  // 渲染顶部
  const u = getUser();
  const headerEl = document.querySelector('.admin-header .user-area');
  if (headerEl) {
    const avatar = u.avatar || '/images/default-avatar.svg';
    headerEl.innerHTML = `
      <a href="profile.html"><img src="${avatar}" id="adminAvatar"></a>
      <span class="username">${u.real_name||u.username} <small style="color:#999;">(${u.role_name||''})</small></span>
      <button onclick="logout()">退出</button>
    `;
  }
  // 加载菜单
  try {
    const tree = await request('/api/auth/menus');
    const sb = document.querySelector('.admin-sidebar .menu');
    if (!sb) return;
    sb.innerHTML = tree.map(m => renderMenuItem(m, activePath)).join('');
  } catch(e){}
}

function renderMenuItem(m, activePath) {
  if (m.children && m.children.length) {
    return `<li>
      <div class="group-title">${m.menu_name}</div>
      <ul class="submenu">
        ${m.children.map(c => `<li><a href="${c.path||'#'}" class="${activePath===c.path?'active':''}"><i class="${c.icon||''}"></i>${c.menu_name}</a></li>`).join('')}
      </ul>
    </li>`;
  }
  return `<li><a href="${m.path||'#'}" class="${activePath===m.path?'active':''}"><i class="${m.icon||''}"></i>${m.menu_name}</a></li>`;
}
