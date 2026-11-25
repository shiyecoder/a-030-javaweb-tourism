/**
 * 后台页面布局快速创建：renderAdminPage(title, activePath, contentHtml)
 * 直接写在每个页面里更直观，这里只提供工具：
 * - dialog 打开、关闭
 * - confirm 简易封装
 */
function openModal(id) { document.getElementById(id).classList.add('active'); }
function closeModal(id) { document.getElementById(id).classList.remove('active'); }
function confirmAsk(msg) { return confirm(msg); }

/**
 * 通用列表页面控制器
 * options: { url, searchFormId, tableId, pagerId, columns:[{title,key,render?}], opts:{size?} }
 */
function ListController(options) {
  this.opts = Object.assign({ size: 10 }, options);
  this.page = 1;
  this.size = this.opts.opts && this.opts.opts.size || 10;
}
ListController.prototype.load = async function(p) {
  this.page = p || 1;
  const fd = new FormData(document.getElementById(this.opts.searchFormId));
  const qs = new URLSearchParams({ page: this.page, size: this.size });
  for (const [k,v] of fd.entries()) if (v !== '') qs.append(k, v);
  try {
    const d = await request(this.opts.url + '?' + qs.toString());
    const cols = this.opts.columns;
    const tbl = document.getElementById(this.opts.tableId);
    tbl.innerHTML = `
      <thead><tr>${cols.map(c=>`<th>${c.title}</th>`).join('')}</tr></thead>
      <tbody>${d.list.map(row => `<tr>${cols.map(c => `<td>${c.render ? c.render(row) : (row[c.key] ?? '')}</td>`).join('')}</tr>`).join('') || `<tr><td colspan="${cols.length}" class="empty">暂无数据</td></tr>`}</tbody>
    `;
    renderPagination(this.opts.pagerId, d.total, d.page, d.size, p => this.load(p));
    this._lastData = d;
    if (this.opts.afterLoad) this.opts.afterLoad(d);
  } catch(e){}
};
ListController.prototype.bind = function() {
  const f = document.getElementById(this.opts.searchFormId);
  if (f) f.onsubmit = e => { e.preventDefault(); this.load(1); };
  this.load(1);
};
