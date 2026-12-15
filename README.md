# 基于html5的旅游信息管理系统的设计与实现

**项目编号** `A-030`  
**技术栈** 见项目说明

需要源码、SQL 或配套资料，请通过[领取说明](https://github.com/shiyecoder/project-showcase/blob/main/GET-PROJECT.md)里的微信或抖音联系，发送「领取项目 A-030，基于html5的旅游信息管理系统的设计与实现」。具体材料以回复为准。

## 项目简介

为管理员提供角色、民宿、订单、菜单、房间、用户等后台管理能力，保证基础数据可维护、业务记录可追溯。

以 9 张数据表承载业务实体，保证t_role、t_menu、t_role_menu、t_user之间的关联关系在数据库层面有明确约束。

**功能范围覆盖**　民宿图文展示、房型与价格日历、在线预订下单、订单状态流转、入住评价、后台数据大屏。

#### 适用角色

- 为角色分配菜单权限（树形结构）。
- 菜单管理选项在分配菜单树中需要隐藏。

#### 核心功能

基于HTML5的乡村民宿旅游信息管理系统。

- **用户登录**　用户名 + 密码，登录态使用 JWT Token 存储。

**民宿展示模块**

- 首页轮播图、推荐民宿、热门民宿。
- **民宿列表**　分页展示，卡片形式（图片、名称、地址、起价、评分）。
- **筛选**　按地址（关键字）、价格区间、房型、评分排序。
- **民宿详情**　基本信息、轮播图、房间列表、用户评价。

- **订单状态**　待确认 / 已确认 / 已入住 / 已离店 / 已取消。

提交评分（1-5星）和文字评价。

**个人中心**

修改个人信息（真实姓名、手机号）。头像上传后右上角同步显示。

角色校验（仅 admin / staff 可登录后台）。

总订单数 / 总收入 / 总用户数 / 民宿数（数字卡片）。

**民宿管理**

- **民宿列表（分页 + 搜索**　名称、地址）。
- 添加 / 编辑民宿（图片上传组件）。
- **字段**　名称、地址、电话、简介、主图、创建时间。

**房间管理**

- **房间列表（分页 + 搜索**　所属民宿、房型）。
- **字段**　所属民宿、房型、价格、面积、设施、库存、图片。

**订单管理**

- **订单列表（分页 + 搜索**　订单号、状态、日期范围）。
- **字段**　订单号、用户、民宿、房间、入住日期、离店日期、状态、金额。

**用户管理**

- **用户列表（分页 + 搜索**　用户名、角色）。
- **字段**　用户名、真实姓名、手机号、角色、头像、创建时间。

- **评价列表（分页 + 搜索**　民宿、评分）。

**菜单管理**

- **字段**　菜单名称、上级菜单、路径、图标、排序、是否隐藏。
- 整个菜单管理入口对普通用户隐藏（仅 superadmin 可见）。

- **状态驱动**　2 个字段使用枚举值表达业务状态（如 t_menu.hidden、t_user.status），状态流转在服务层集中处理，前端只做展示。

该模块的接口由框架路由直接映射到处理函数，核心逻辑集中在服务端对数据表的读写与参数校验上。请求参数与返回结构遵循第 2 章 3.4 节的统一约定。

**安全设计**

- **认证机制**　登录成功后签发 Token，后续请求在请求头携带。服务端拦截器统一校验。
- **越权防护**　查询与修改操作均带当前登录用户 ID 作为条件，防止通过改 URL 参数访问他人数据。

**性能优化**

- **索引**　主键与常用查询字段（如 t_role、t_menu、t_role_menu）建立索引，9 张表带显式索引定义。
- **静态资源**　图片统一存放于 uploads / static 目录，由服务端直接返回，避免重复读写数据库。

#### 系统设计

- **架构**　B/S 三层架构（表示层 / 业务逻辑层 / 数据访问层）。

请求自上而下穿过各层，返回值再自下而上封装。登录态校验通过装饰器注入到每个接口函数上。

本系统前端为静态页面，未使用前端框架，页面之间通过超链接跳转，数据由后端模板或接口直接渲染。

## 界面截图

[![系统首页](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/01.jpg)](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/01.jpg)
[![列表页](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/02.jpg)](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/02.jpg)

[![详情页](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/03.jpg)](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/03.jpg)
[![登录页面](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/04.jpg)](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/04.jpg)

[![注册页面](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/05.jpg)](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/05.jpg)
[![注册页面](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/06.jpg)](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/06.jpg)

[![系统界面7](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/07.jpg)](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/07.jpg)
[![系统界面7](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/08.jpg)](https://raw.githubusercontent.com/shiyecoder/project-showcase/5ad9983a76d435fe94f93edc072fbd6611e673f4/assets/project-details/a-030/08.jpg)

图片来自项目文档中的界面图。

### 演示视频

原项目包含演示视频。联系时发送「领取项目 A-030」，可一并询问对应视频。

[返回项目总目录](https://github.com/shiyecoder/project-showcase)
