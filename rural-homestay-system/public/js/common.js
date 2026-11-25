/**
 * 全局通用 JS
 * 包含：
 * - request：封装AJAX
 * - 时间格式化（前端全局函数）
 * - Toast 提示
 * - 登录态管理
 * - 分页渲染
 * - 上传组件
 */
window.API_BASE = '';

/* ====== 时间格式化（全局）====== */
function formatDate(date, fmt) {
  if (!date) return '';
  const d = new Date(date);
  if (isNaN(d.getTime())) return String(date);
  fmt = fmt || 'YYYY-MM-DD HH:mm:ss';
  const pad = n => String(n).padStart(2, '0');
  return fmt
    .replace('YYYY', d.getFullYear())
    .replace('MM', pad(d.getMonth() + 1))
    .replace('DD', pad(d.getDate()))
    .replace('HH', pad(d.getHours()))
    .replace('mm', pad(d.getMinutes()))
    .replace('ss', pad(d.getSeconds()));
}

/* ====== 登录态管理 ====== */
function getToken() { return localStorage.getItem('token') || ''; }
function setToken(t) { localStorage.setItem('token', t); }
function getUser() { try { return JSON.parse(localStorage.getItem('user') || 'null'); } catch (e) { return null; } }
function setUser(u) { localStorage.setItem('user', JSON.stringify(u)); }
function logout() {
  localStorage.removeItem('token'); localStorage.removeItem('user');
  location.href = location.pathname.includes('/admin/') ? 'login.html' : '/login.html';
}

/* ====== 请求封装 ====== */
function request(url, opts = {}) {
  opts.headers = Object.assign({ 'Content-Type': 'application/json' }, opts.headers || {});
  const token = getToken();
  if (token) opts.headers['Authorization'] = 'Bearer ' + token;
  if (opts.body && typeof opts.body !== 'string' && !(opts.body instanceof FormData)) {
    opts.body = JSON.stringify(opts.body);
  }
  if (opts.body instanceof FormData) delete opts.headers['Content-Type'];
  return fetch(API_BASE + url, opts).then(r => r.json()).then(res => {
    if (res.code === 401) { toast('登录已过期', 'error'); setTimeout(logout, 800); throw new Error('401'); }
    if (res.code !== 200) { toast(res.msg || '请求失败', 'error'); throw new Error(res.msg); }
    return res.data;
  });
}

/* ====== Toast ====== */
function toast(msg, type = 'success') {
  let cont = document.getElementById('toast-container');
  if (!cont) { cont = document.createElement('div'); cont.id = 'toast-container'; document.body.appendChild(cont); }
  const div = document.createElement('div');
  div.className = 'toast ' + type;
  div.textContent = msg;
  cont.appendChild(div);
  setTimeout(() => { div.style.opacity = 0; setTimeout(() => div.remove(), 300); }, 2200);
}

/* ====== 分页渲染 ======
 * mountId: 容器ID
 * total/page/size
 * onChange(page)
 */
function renderPagination(mountId, total, page, size, onChange) {
  const el = document.getElementById(mountId);
  if (!el) return;
  const totalPage = Math.max(1, Math.ceil(total / size));
  const html = [];
  html.push(`<span class="page-info">共 ${total} 条 / 第 ${page}/${totalPage} 页</span>`);
  html.push(`<button ${page <= 1 ? 'disabled' : ''} data-p="${page - 1}">&lt;</button>`);
  // 显示最多 7 个页码
  let start = Math.max(1, page - 3), end = Math.min(totalPage, start + 6);
  start = Math.max(1, end - 6);
  for (let i = start; i <= end; i++) {
    html.push(`<button class="${i === page ? 'active' : ''}" data-p="${i}">${i}</button>`);
  }
  html.push(`<button ${page >= totalPage ? 'disabled' : ''} data-p="${page + 1}">&gt;</button>`);
  el.innerHTML = html.join('');
  el.querySelectorAll('button[data-p]').forEach(b => {
    b.onclick = () => { const p = parseInt(b.dataset.p); if (p >= 1 && p <= totalPage) onChange(p); };
  });
}

/* ====== 上传组件 ======
 * 调用 mountUploader('#mountId', { value:'/uploads/x.jpg', type:'normal'|'avatar', onChange: url=>{} })
 */
function mountUploader(selector, opts = {}) {
  let el;
  if (typeof selector === 'string') {
    // 支持传 'id'、'#id'、'.cls' 等选择器
    el = document.querySelector(selector) || document.getElementById(selector);
  } else {
    el = selector;
  }
  if (!el) return;
  el.classList.add('uploader');
  const isAvatar = opts.type === 'avatar';
  el.innerHTML = `
    <div class="preview">${opts.value ? `<img src="${opts.value}">` : '<span>+ 上传</span>'}</div>
    <input type="file" accept="image/*">
  `;
  const preview = el.querySelector('.preview');
  const input = el.querySelector('input');
  preview.onclick = () => input.click();
  input.onchange = async () => {
    if (!input.files[0]) return;
    const fd = new FormData(); fd.append('file', input.files[0]);
    try {
      const url = isAvatar ? '/api/profile/avatar' : `/api/upload?type=${opts.type || 'normal'}`;
      const data = await request(url, { method: 'POST', body: fd });
      preview.innerHTML = `<img src="${data.url}">`;
      el.dataset.value = data.url;
      if (opts.onChange) opts.onChange(data.url);
      toast('上传成功');
    } catch (e) {}
  };
  if (opts.value) el.dataset.value = opts.value;
}

/* ====== 顶部导航渲染（前台）======*/
function renderTopNav(activeKey) {
  const u = getUser();
  const headerEl = document.querySelector('.site-header .user-area');
  if (!headerEl) return;
  if (u) {
    const avatar = u.avatar ? u.avatar : '/images/default-avatar.svg';
    headerEl.innerHTML = `
      <a href="/profile.html"><img src="${avatar}" id="navAvatar"></a>
      <span class="username">${u.real_name || u.username}</span>
      <button class="btn-link" onclick="logout()">退出</button>
    `;
  } else {
    headerEl.innerHTML = `
      <a href="/login.html" class="btn-link">登录</a>
      <a href="/register.html" class="btn-link">注册</a>
    `;
  }
  // 高亮菜单
  document.querySelectorAll('.site-header nav a').forEach(a => {
    if (a.dataset.key === activeKey) a.classList.add('active');
  });
}

/* ====== 订单状态映射 ======*/
const ORDER_STATUS = {
  pending: '待确认',
  confirmed: '已确认',
  checked_in: '已入住',
  checked_out: '已离店',
  cancelled: '已取消'
};
function statusTag(s) {
  return `<span class="tag tag-${s}">${ORDER_STATUS[s] || s}</span>`;
}

/* ====== URL 参数 ======*/
function getQuery(name) { return new URLSearchParams(location.search).get(name); }

/* ====== 登录守卫 ======*/
function requireLogin() { if (!getToken()) { toast('请先登录', 'warn'); setTimeout(() => location.href = '/login.html', 800); return false; } return true; }
