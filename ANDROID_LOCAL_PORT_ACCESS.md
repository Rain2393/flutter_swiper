# Android 模拟器访问本地电脑端口指南

## 核心要点

在 Android Studio 模拟器中访问本地电脑（宿主机）开启的端口，需要使用特殊的 IP 地址：**`10.0.2.2`**

这个 IP 地址是 Android 模拟器提供的特殊地址，专门用于访问宿主机的 localhost。

## 使用方法

### 1. 基本用法

如果你的本地电脑在端口 `8080` 上运行了一个服务，在模拟器中应该这样访问：

```
http://10.0.2.2:8080
```

而不是：
```
http://localhost:8080  ❌
http://127.0.0.1:8080   ❌
```

### 2. 配置网络安全策略（HTTP 明文流量）

如果使用 HTTP（非 HTTPS），Android 9.0 (API 28) 及以上版本默认禁止明文流量。需要配置网络安全策略：

#### 方法一：在 AndroidManifest.xml 中配置（推荐用于开发环境）

在 `AndroidManifest.xml` 的 `<application>` 标签中添加：

```xml
<application
    android:usesCleartextTraffic="true"
    ...>
```

#### 方法二：创建网络安全配置文件（推荐用于生产环境）

1. 在 `res/xml/` 目录下创建 `network_security_config.xml`：

```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="true">
        <trust-anchors>
            <certificates src="system" />
        </trust-anchors>
    </base-config>
</network-security-config>
```

2. 在 `AndroidManifest.xml` 中引用：

```xml
<application
    android:networkSecurityConfig="@xml/network_security_config"
    ...>
```

### 3. Flutter/Dart 代码示例

首先，在 `pubspec.yaml` 中添加 http 依赖：

```yaml
dependencies:
  http: ^1.1.0
```

然后运行 `flutter pub get`。

代码示例：

```dart
import 'package:http/http.dart' as http;

// 访问本地端口
Future<void> fetchData() async {
  // 使用 10.0.2.2 访问宿主机端口
  final response = await http.get(Uri.parse('http://10.0.2.2:8080/api/data'));
  
  if (response.statusCode == 200) {
    print('数据获取成功: ${response.body}');
  } else {
    print('请求失败: ${response.statusCode}');
  }
}
```

### 4. 网络图片加载示例

```dart
Image.network('http://10.0.2.2:8080/images/photo.jpg')
```

## 端口映射说明

- `10.0.2.2` - 宿主机 localhost
- `10.0.2.3` - 宿主机 DNS 服务器
- `10.0.2.4` - 宿主机第一个网络接口

## 常见问题

### Q: 为什么使用 localhost 或 127.0.0.1 无法访问？
A: 在模拟器中，`localhost` 和 `127.0.0.1` 指向的是模拟器自身，而不是宿主机。必须使用 `10.0.2.2`。

### Q: HTTPS 服务需要特殊配置吗？
A: 如果使用 HTTPS，不需要配置 `usesCleartextTraffic`，但需要确保证书有效。

### Q: 如何查看宿主机 IP 地址？
A: 虽然可以使用宿主机实际 IP，但 `10.0.2.2` 是更简单可靠的方法。

## 注意事项

1. **仅适用于模拟器**：`10.0.2.2` 只在 Android 模拟器中有效，真机上需要使用实际 IP 地址
2. **防火墙**：确保宿主机防火墙允许模拟器访问
3. **服务绑定**：确保本地服务绑定到 `0.0.0.0` 或 `127.0.0.1`，而不是只绑定到特定网络接口

## 真机调试

如果需要在真机上访问开发电脑的端口：

1. 确保手机和电脑在同一局域网
2. 使用电脑的实际局域网 IP（如 `192.168.1.100:8080`）
3. 确保防火墙允许连接
