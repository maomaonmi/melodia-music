class EditProfileManager {
    constructor() {
        this.currentUser = null;
        this.selectedAvatarFile = null;
        this.init();
    }

    async init() {
        console.log('初始化编辑资料管理器');
        
        // 加载用户信息
        await this.loadUserInfo();
        
        // 绑定表单提交事件
        document.getElementById('edit-profile-form').addEventListener('submit', (e) => {
            e.preventDefault();
            this.handleSave();
        });
    }

    async loadUserInfo() {
        console.log('=== 加载用户信息 ===');
        
        try {
            // 优先从 userStatusManager 获取用户信息
            if (window.userStatusManager && window.userStatusManager.currentUser) {
                this.currentUser = window.userStatusManager.currentUser;
                console.log('从userStatusManager加载用户信息:', this.currentUser);
                this.fillForm();
                return;
            }
            
            // 如果 userStatusManager 还没准备好，等待一小段时间
            if (!window.userStatusManager) {
                console.log('userStatusManager 还未初始化，等待500ms...');
                await new Promise(resolve => setTimeout(resolve, 500));
                
                if (window.userStatusManager && window.userStatusManager.currentUser) {
                    this.currentUser = window.userStatusManager.currentUser;
                    console.log('等待后从userStatusManager加载用户信息:', this.currentUser);
                    this.fillForm();
                    return;
                }
            }
            
            // 从localStorage获取用户信息
            const userData = localStorage.getItem('netease_user_info');
            console.log('localStorage.getItem("netease_user_info"):', userData);
            console.log('userData 是否为空:', userData === null);
            console.log('userData 是否为空字符串:', userData === '');
            
            if (userData && userData.trim() !== '') {
                this.currentUser = JSON.parse(userData);
                console.log('从localStorage加载用户信息:', this.currentUser);
                this.fillForm();
            } else {
                console.log('localStorage中没有用户信息，尝试从API获取');
                // 如果本地没有，从API获取
                const response = await fetch('/api/netease/login/status');
                const result = await response.json();
                
                console.log('API响应:', result);
                const innerData = result.data?.data || result.data;
                if (innerData && innerData.profile) {
                    this.currentUser = innerData.profile;
                    console.log('从API加载用户信息:', this.currentUser);
                    this.fillForm();
                } else {
                    console.error('无法获取用户信息');
                    this.showError('nickname-error', '无法获取用户信息，请先登录');
                }
            }
        } catch (error) {
            console.error('加载用户信息失败:', error);
            this.showError('nickname-error', '加载用户信息失败');
        }
    }

    fillForm() {
        if (!this.currentUser) return;
        
        console.log('填充表单数据');
        console.log('当前用户信息:', JSON.stringify(this.currentUser, null, 2));
        
        // 用户信息可能在 profile 字段中，也可能直接在根节点
        const profile = this.currentUser.profile || this.currentUser;
        
        // 填充头像
        if (profile.avatarUrl || profile.avatar) {
            document.getElementById('current-avatar').src = profile.avatarUrl || profile.avatar;
        }
        
        // 填充昵称
        if (profile.nickname) {
            document.getElementById('nickname').value = profile.nickname;
        }
        
        // 填充性别
        if (profile.gender !== undefined) {
            document.getElementById('gender').value = profile.gender;
        }
        
        // 填充生日
        if (profile.birthday) {
            const birthday = new Date(profile.birthday);
            const year = birthday.getFullYear();
            const month = String(birthday.getMonth() + 1).padStart(2, '0');
            const day = String(birthday.getDate()).padStart(2, '0');
            document.getElementById('birthday').value = `${year}-${month}-${day}`;
        }
        
        // 填充省份
        if (profile.province) {
            document.getElementById('province').value = profile.province;
            this.loadCities();
            
            // 填充城市
            if (profile.city) {
                setTimeout(() => {
                    document.getElementById('city').value = profile.city;
                }, 100);
            }
        }
        
        // 填充签名
        if (profile.signature) {
            document.getElementById('signature').value = profile.signature;
        }
    }

    handleAvatarSelect(event) {
        const file = event.target.files[0];
        if (!file) return;
        
        console.log('选择头像文件:', file.name);
        
        // 验证文件类型
        const validTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
        if (!validTypes.includes(file.type)) {
            this.showError('avatar-error', '只支持 JPG、PNG、GIF、WEBP 格式的图片');
            return;
        }
        
        // 验证文件大小（最大5MB）
        if (file.size > 5 * 1024 * 1024) {
            this.showError('avatar-error', '图片大小不能超过5MB');
            return;
        }
        
        // 预览图片
        const reader = new FileReader();
        reader.onload = (e) => {
            document.getElementById('current-avatar').src = e.target.result;
        };
        reader.readAsDataURL(file);
        
        this.selectedAvatarFile = file;
        this.showSuccess('avatar-success', '头像已选择，点击保存按钮上传');
        this.hideError('avatar-error');
    }

    async handleSave() {
        console.log('=== 开始保存用户信息 ===');
        
        const saveBtn = document.getElementById('save-btn');
        saveBtn.disabled = true;
        saveBtn.innerHTML = '<span class="loading"></span> 保存中...';
        
        try {
            // 如果选择了新头像，先上传头像
            if (this.selectedAvatarFile) {
                console.log('上传新头像...');
                const avatarResult = await this.uploadAvatar();
                if (!avatarResult) {
                    saveBtn.disabled = false;
                    saveBtn.textContent = '保存修改';
                    return;
                }
            }
            
            // 更新用户信息
            console.log('更新用户信息...');
            const updateResult = await this.updateUserInfo();
            
            if (updateResult) {
                console.log('✓ 保存成功');
                this.showSuccessMessage('个人资料更新成功！');
                
                // 刷新用户信息
                await this.loadUserInfo();
                
                // 延迟跳转
                setTimeout(() => {
                    window.location.href = 'profile.jsp';
                }, 1500);
            }
        } catch (error) {
            console.error('保存失败:', error);
            this.showError('nickname-error', '保存失败，请重试');
        } finally {
            saveBtn.disabled = false;
            saveBtn.textContent = '保存修改';
        }
    }

    async uploadAvatar() {
        console.log('=== 上传头像 ===');
        
        if (!this.selectedAvatarFile) {
            console.log('没有选择新头像，跳过上传');
            return true;
        }
        
        try {
            const formData = new FormData();
            formData.append('imgFile', this.selectedAvatarFile);
            
            const cookie = localStorage.getItem('netease_cookie') || '';
            console.log('发送头像上传请求...');
            const response = await fetch(`/api/netease/avatar/upload?cookie=${encodeURIComponent(cookie)}`, {
                method: 'POST',
                body: formData
            });
            
            const result = await response.json();
            console.log('头像上传响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200) {
                console.log('✓ 头像上传成功');
                this.showSuccess('avatar-success', '头像上传成功');
                this.hideError('avatar-error');
                return true;
            } else {
                console.error('✗ 头像上传失败:', result.message);
                this.showError('avatar-error', result.message || '头像上传失败');
                return false;
            }
        } catch (error) {
            console.error('✗ 头像上传异常:', error);
            this.showError('avatar-error', '头像上传失败，请检查网络连接');
            return false;
        }
    }

    async updateUserInfo() {
        console.log('=== 更新用户信息 ===');
        
        const nickname = document.getElementById('nickname').value.trim();
        const gender = document.getElementById('gender').value;
        const birthday = document.getElementById('birthday').value;
        const province = document.getElementById('province').value;
        const city = document.getElementById('city').value;
        const signature = document.getElementById('signature').value.trim();
        
        console.log('更新参数:');
        console.log('  昵称:', nickname);
        console.log('  性别:', gender);
        console.log('  生日:', birthday);
        console.log('  省份:', province);
        console.log('  城市:', city);
        console.log('  签名:', signature);
        
        // 验证必填项
        if (!nickname) {
            this.showError('nickname-error', '昵称不能为空');
            return false;
        }
        
        try {
            const params = new URLSearchParams();
            if (nickname) params.append('nickname', nickname);
            if (gender) params.append('gender', gender);
            if (birthday) {
                const timestamp = new Date(birthday).getTime();
                params.append('birthday', timestamp);
            }
            if (province) params.append('province', province);
            if (city) params.append('city', city);
            if (signature) params.append('signature', signature);
            
            const cookie = localStorage.getItem('netease_cookie') || '';
            console.log('发送用户信息更新请求...');
            const response = await fetch(`/api/netease/user/update?${params.toString()}&cookie=${encodeURIComponent(cookie)}`, {
                method: 'POST'
            });
            
            const result = await response.json();
            console.log('用户信息更新响应:', JSON.stringify(result, null, 2));
            
            if (result.code === 200) {
                console.log('✓ 用户信息更新成功');
                this.hideError('nickname-error');
                this.hideError('birthday-error');
                this.hideError('signature-error');
                return true;
            } else {
                console.error('✗ 用户信息更新失败:', result.message);
                this.showError('nickname-error', result.message || '更新失败');
                return false;
            }
        } catch (error) {
            console.error('✗ 用户信息更新异常:', error);
            this.showError('nickname-error', '更新失败，请检查网络连接');
            return false;
        }
    }

    loadCities() {
        console.log('加载城市列表');
        
        const provinceCode = document.getElementById('province').value;
        const citySelect = document.getElementById('city');
        
        // 清空城市列表
        citySelect.innerHTML = '<option value="">请选择</option>';
        
        if (!provinceCode) {
            return;
        }
        
        // 省份-城市映射
        const cityMap = {
            '110000': ['110100'], // 北京市
            '310000': ['310100'], // 上海市
            '440000': ['440100', '440300', '440400', '440500', '440600', '440700', '440800', '440900', '441200', '441300', '441400', '441500', '441600', '441700', '441800', '441900', '442000'], // 广东省
            '330000': ['330100', '330200', '330300', '330400', '330500', '330600', '330700', '330800', '330900', '331000', '331100'], // 浙江省
            '320000': ['320100', '320200', '320300', '320400', '320500', '320600', '320700', '320800', '320900', '321000', '321100', '321200', '321300'], // 江苏省
            '420000': ['420100', '420200', '420300', '420500', '420600', '420700', '420800', '420900', '421000', '421100', '421200', '421300'], // 湖北省
            '430000': ['430100', '430200', '430300', '430400', '430500', '430600', '430700', '430800', '430900', '431000', '431100', '431200', '431300'], // 湖南省
            '410000': ['410100', '410200', '410300', '410400', '410500', '410600', '410700', '410800', '410900', '411000', '411100', '411200', '411300', '411400', '411500', '411600', '411700', '411800', '411900'], // 河南省
            '370000': ['370100', '370200', '370300', '370400', '370500', '370600', '370700', '370800', '370900', '371000', '371100', '371200', '371300', '371400', '371500', '371600', '371700'], // 山东省
            '340000': ['340100', '340200', '340300', '340400', '340500', '340600', '340700', '340800', '341000', '341100', '341200', '341300', '341500', '341600', '341700', '341800'], // 安徽省
            '350000': ['350100', '350200', '350300', '350400', '350500', '350600', '350700', '350800', '350900'], // 福建省
            '500000': ['500100'], // 重庆市
            '510000': ['510100', '510300', '510400', '510500', '510600', '510700', '510800', '510900', '511000', '511100', '511300', '511400', '511500', '511600', '511700', '511800', '511900', '512000'], // 四川省
            '520000': ['520100', '520200', '520300', '520400', '520500', '520600'], // 贵州省
            '530000': ['530100', '530300', '530400', '530500', '530600', '530700', '530800', '530900'], // 云南省
            '540000': ['540100', '540200', '540300', '540400', '540500', '540600'], // 西藏
            '610000': ['610100', '610200', '610300', '610400', '610500', '610600', '610700', '610800', '610900', '611000'], // 陕西省
            '620000': ['620100', '620200', '620300', '620400', '620500', '620600', '620700', '620800', '620900', '621000', '621100', '621200'], // 甘肃省
            '630000': ['630100', '630200'], // 青海省
            '640000': ['640100', '640200', '640300', '640400', '640500'], // 宁夏
            '650000': ['650100', '650200', '650400', '650500'], // 新疆
            '210000': ['210100', '210200', '210300', '210400', '210500', '210600', '210700', '210800', '210900', '211000', '211100', '211200', '211300', '211400'], // 辽宁省
            '220000': ['220100', '220200', '220300', '220400', '220500', '220600', '220700', '220800'], // 吉林省
            '230000': ['230100', '230200', '230300', '230400', '230500', '230600', '230700', '230800', '230900', '231000', '231100', '231200', '231300'], // 黑龙江省
            '140000': ['140100', '140200', '140300', '140400', '140500', '140600', '140700', '140800', '140900', '141000', '141100'], // 山西省
            '150000': ['150100', '150200', '150300', '150400', '150500', '150600', '150700', '150800', '150900'], // 内蒙古
            '360000': ['360100', '360200', '360300', '360400', '360500', '360600', '360700', '360800', '360900', '361000', '361100'], // 江西省
            '450000': ['450100', '450200', '450300', '450400', '450500', '450600', '450700', '450800', '450900', '451000', '451100', '451200', '451300', '451400'], // 广西
            '460000': ['460100', '460200', '460300', '460400', '460500'], // 海南省
            '810000': ['810000'], // 香港
            '820000': ['820000'], // 澳门
            '710000': ['710000'] // 台湾
        };
        
        const cityNameMap = {
            '110100': '北京市',
            '310100': '上海市',
            '440100': '广州市', '440300': '深圳市', '440400': '珠海市', '440500': '汕头市', '440600': '佛山市', '440700': '江门市', '440800': '湛江市', '440900': '茂名市', '441200': '肇庆市', '441300': '惠州市', '441400': '梅州市', '441500': '汕尾市', '441600': '河源市', '441700': '阳江市', '441800': '清远市', '441900': '东莞市', '442000': '中山市',
            '330100': '杭州市', '330200': '宁波市', '330300': '温州市', '330400': '嘉兴市', '330500': '湖州市', '330600': '绍兴市', '330700': '金华市', '330800': '衢州市', '330900': '舟山市', '331000': '台州市', '331100': '丽水市',
            '320100': '南京市', '320200': '无锡市', '320300': '徐州市', '320400': '常州市', '320500': '苏州市', '320600': '南通市', '320700': '连云港市', '320800': '淮安市', '320900': '盐城市', '321000': '扬州市', '321100': '镇江市', '321200': '泰州市', '321300': '宿迁市',
            '420100': '武汉市', '420200': '黄石市', '420300': '十堰市', '420500': '宜昌市', '420600': '襄阳市', '420700': '鄂州市', '420800': '荆门市', '420900': '孝感市', '421000': '荆州市', '421100': '黄冈市', '421200': '咸宁市', '421300': '随州市',
            '430100': '长沙市', '430200': '株洲市', '430300': '湘潭市', '430400': '衡阳市', '430500': '邵阳市', '430600': '岳阳市', '430700': '常德市', '430800': '张家界市', '430900': '益阳市', '431000': '郴州市', '431100': '永州市', '431200': '怀化市', '431300': '娄底市',
            '410100': '郑州市', '410200': '开封市', '410300': '洛阳市', '410400': '平顶山市', '410500': '安阳市', '410600': '鹤壁市', '410700': '新乡市', '410800': '焦作市', '410900': '濮阳市', '411000': '许昌市', '411100': '漯河市', '411200': '三门峡市', '411300': '南阳市', '411400': '商丘市', '411500': '信阳市', '411600': '周口市', '411700': '驻马店市', '411800': '济源市', '411900': '省直辖县级行政区划',
            '370100': '济南市', '370200': '青岛市', '370300': '淄博市', '370400': '枣庄市', '370500': '东营市', '370600': '烟台市', '370700': '潍坊市', '370800': '济宁市', '370900': '泰安市', '371000': '威海市', '371100': '日照市', '371200': '临沂市', '371300': '德州市', '371400': '聊城市', '371500': '滨州市', '371600': '菏泽市', '371700': '省直辖县级行政区划',
            '340100': '合肥市', '340200': '芜湖市', '340300': '蚌埠市', '340400': '淮南市', '340500': '马鞍山市', '340600': '淮北市', '340700': '铜陵市', '340800': '安庆市', '340900': '黄山市', '341000': '滁州市', '341100': '阜阳市', '341200': '宿州市', '341500': '六安市', '341600': '亳州市', '341700': '池州市', '341800': '宣城市',
            '350100': '福州市', '350200': '厦门市', '350300': '莆田市', '350400': '三明市', '350500': '泉州市', '350600': '漳州市', '350700': '南平市', '350800': '龙岩市', '350900': '宁德市',
            '500100': '重庆市',
            '510100': '成都市', '510300': '自贡市', '510400': '攀枝花市', '510500': '泸州市', '510600': '德阳市', '510700': '绵阳市', '510800': '广元市', '510900': '遂宁市', '511000': '内江市', '511100': '乐山市', '511300': '南充市', '511400': '眉山市', '511500': '宜宾市', '511600': '广安市', '511700': '达州市', '511800': '雅安市', '511900': '巴中市', '512000': '资阳市',
            '520100': '贵阳市', '520200': '六盘水市', '520300': '遵义市', '520400': '安顺市', '520500': '毕节市', '520600': '铜仁市',
            '530100': '昆明市', '530300': '曲靖市', '530400': '玉溪市', '530500': '保山市', '530600': '昭通市', '530700': '丽江市', '530800': '普洱市', '530900': '临沧市',
            '540100': '拉萨市', '540200': '日喀则市', '540300': '昌都市', '540400': '林芝市', '540500': '山南市', '540600': '那曲市',
            '610100': '西安市', '610200': '铜川市', '610300': '宝鸡市', '610400': '咸阳市', '610500': '渭南市', '610600': '延安市', '610700': '汉中市', '610800': '榆林市', '610900': '安康市', '611000': '商洛市',
            '620100': '兰州市', '620200': '嘉峪关市', '620300': '金昌市', '620400': '白银市', '620500': '天水市', '620600': '武威市', '620700': '张掖市', '620800': '平凉市', '620900': '酒泉市', '621000': '庆阳市', '621100': '定西市', '621200': '陇南市',
            '630100': '西宁市', '630200': '海东市',
            '640100': '银川市', '640200': '石嘴山市', '640300': '吴忠市', '640400': '固原市', '640500': '中卫市',
            '650100': '乌鲁木齐市', '650200': '克拉玛依市', '650400': '吐鲁番市', '650500': '哈密市',
            '210100': '沈阳市', '210200': '大连市', '210300': '鞍山市', '210400': '抚顺市', '210500': '本溪市', '210600': '丹东市', '210700': '锦州市', '210800': '营口市', '210900': '阜新市', '211000': '辽阳市', '211100': '盘锦市', '211200': '铁岭市', '211300': '朝阳市', '211400': '葫芦岛市',
            '220100': '长春市', '220200': '吉林市', '220300': '四平市', '220400': '辽源市', '220500': '通化市', '220600': '白山市', '220700': '松原市', '220800': '白城市',
            '230100': '哈尔滨市', '230200': '齐齐哈尔市', '230300': '鸡西市', '230400': '鹤岗市', '230500': '双鸭山市', '230600': '大庆市', '230700': '伊春市', '230800': '佳木斯市', '230900': '七台河市', '231000': '牡丹江市', '231100': '黑河市', '231200': '绥化市', '231300': '大兴安岭地区',
            '140100': '太原市', '140200': '大同市', '140300': '阳泉市', '140400': '长治市', '140500': '晋城市', '140600': '朔州市', '140700': '晋中市', '140800': '运城市', '140900': '忻州市', '141000': '临汾市', '141100': '吕梁市',
            '150100': '呼和浩特市', '150200': '包头市', '150300': '乌海市', '150400': '赤峰市', '150500': '通辽市', '150600': '鄂尔多斯市', '150700': '呼伦贝尔市', '150800': '巴彦淖尔市', '150900': '乌兰察布市',
            '360100': '南昌市', '360200': '景德镇市', '360300': '萍乡市', '360400': '九江市', '360500': '新余市', '360600': '鹰潭市', '360700': '赣州市', '360800': '吉安市', '360900': '宜春市', '361000': '抚州市', '361100': '上饶市',
            '450100': '南宁市', '450200': '柳州市', '450300': '桂林市', '450400': '梧州市', '450500': '北海市', '450600': '防城港市', '450700': '钦州市', '450800': '贵港市', '450900': '玉林市', '451000': '百色市', '451100': '贺州市', '451200': '河池市', '451300': '来宾市', '451400': '崇左市',
            '460100': '海口市', '460200': '三亚市', '460300': '三沙市', '460400': '儋州市', '460500': '省直辖县级行政区划',
            '810000': '香港特别行政区',
            '820000': '澳门特别行政区',
            '710000': '台湾省'
        };
        
        const cities = cityMap[provinceCode] || [];
        cities.forEach(cityCode => {
            const option = document.createElement('option');
            option.value = cityCode;
            option.textContent = cityNameMap[cityCode] || cityCode;
            citySelect.appendChild(option);
        });
    }

    showError(elementId, message) {
        const errorElement = document.getElementById(elementId);
        if (errorElement) {
            errorElement.textContent = message;
            errorElement.style.display = 'block';
        }
    }

    hideError(elementId) {
        const errorElement = document.getElementById(elementId);
        if (errorElement) {
            errorElement.style.display = 'none';
        }
    }

    showSuccess(elementId, message) {
        const successElement = document.getElementById(elementId);
        if (successElement) {
            successElement.textContent = message;
            successElement.style.display = 'block';
        }
    }

    hideSuccess(elementId) {
        const successElement = document.getElementById(elementId);
        if (successElement) {
            successElement.style.display = 'none';
        }
    }

    showSuccessMessage(message) {
        alert(message);
    }
}

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', () => {
    new EditProfileManager();
});