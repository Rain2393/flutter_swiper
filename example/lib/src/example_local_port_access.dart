import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// 示例：如何在 Android 模拟器中访问本地电脑开启的端口
/// 
/// 关键点：使用 10.0.2.2 代替 localhost 或 127.0.0.1
class ExampleLocalPortAccess extends StatefulWidget {
  @override
  _ExampleLocalPortAccessState createState() => _ExampleLocalPortAccessState();
}

class _ExampleLocalPortAccessState extends State<ExampleLocalPortAccess> {
  String _responseText = '点击按钮测试连接';
  bool _isLoading = false;

  /// 测试访问本地端口
  /// 
  /// 在 Android 模拟器中，使用 10.0.2.2 访问宿主机的 localhost
  /// 例如：如果本地服务运行在 8080 端口，使用 http://10.0.2.2:8080
  Future<void> _testLocalPort() async {
    setState(() {
      _isLoading = true;
      _responseText = '正在连接...';
    });

    try {
      // 使用 10.0.2.2 访问宿主机端口
      // 将 8080 替换为你实际的端口号
      final url = Uri.parse('http://10.0.2.2:8080');
      
      final response = await http.get(url).timeout(
        Duration(seconds: 5),
        onTimeout: () {
          throw Exception('连接超时');
        },
      );

      setState(() {
        _isLoading = false;
        if (response.statusCode == 200) {
          _responseText = '连接成功！\n状态码: ${response.statusCode}\n响应: ${response.body}';
        } else {
          _responseText = '连接失败\n状态码: ${response.statusCode}';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _responseText = '错误: $e\n\n提示：\n1. 确保本地服务正在运行\n2. 使用 10.0.2.2 而不是 localhost\n3. 检查端口号是否正确';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('访问本地端口示例'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '重要提示',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('在 Android 模拟器中访问本地端口：'),
                    SizedBox(height: 8),
                    Text(
                      '使用: http://10.0.2.2:端口号',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '不要使用: localhost 或 127.0.0.1',
                      style: TextStyle(
                        color: Colors.red,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _testLocalPort,
              child: _isLoading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('测试连接本地端口 (8080)'),
            ),
            SizedBox(height: 16),
            Expanded(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Text(
                      _responseText,
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '代码示例',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "final url = Uri.parse('http://10.0.2.2:8080');\n"
                      "final response = await http.get(url);",
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
