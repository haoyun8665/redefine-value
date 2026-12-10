import Foundation
import Darwin

@main struct IntegrationTests {
    @MainActor static func main()async throws {
        let folder=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString,isDirectory:true)
        defer{try? FileManager.default.removeItem(at:folder)}
        let archive=ReflectionArchive(root:folder)
        try archive.save(["2026-10-26":"第一行\n第二行","../../escape":"bad","2026-10-27":""])
        let file=folder.appendingPathComponent("reflections/2026-10-26.md")
        let first=try String(contentsOf:file,encoding:.utf8);precondition(first.contains("第一行\n第二行"))
        precondition(!FileManager.default.fileExists(atPath:folder.appendingPathComponent("reflections/2026-10-27.md").path))
        let mode=try FileManager.default.attributesOfItem(atPath:file.path)[.posixPermissions] as! NSNumber
        precondition(mode.intValue==0o600)
        try archive.save(["2026-10-26":"修改后的复盘"])
        let edited=try String(contentsOf:file,encoding:.utf8);precondition(edited.contains("修改后的复盘"))
        try archive.save(["2026-10-26":""])
        let cleared=try String(contentsOf:file,encoding:.utf8);precondition(!cleared.contains("修改后的复盘"))
        print("通过：逐日归档、中文换行、覆盖编辑、清空一致性、私有权限、路径校验")
        var reviews:[[String:Any]]=[["id":"review-one","date":"2026-10-26","text":"同日第一条\n第二行"],["id":"review-two","date":"2026-10-26","text":"同日第二条"]]
        try archive.save(["2026-10-26":"旧版复盘原文"],reviews:reviews)
        let legacyData=try Data(contentsOf:file),firstEntry=folder.appendingPathComponent("reflections/entries/review-one.md"),secondEntry=folder.appendingPathComponent("reflections/entries/review-two.md")
        let secondData=try Data(contentsOf:secondEntry);reviews[0]["text"]="第一条修改";reviews[0]["date"]="2026-10-25"
        try archive.save([:],reviews:reviews)
        let preservedLegacy=try Data(contentsOf:file),preservedSecond=try Data(contentsOf:secondEntry),modifiedFirst=try String(contentsOf:firstEntry,encoding:.utf8)
        precondition(legacyData==preservedLegacy && secondData==preservedSecond && modifiedFirst.contains("第一条修改") && modifiedFirst.contains("2026-10-25"))
        let entryFiles=try FileManager.default.contentsOfDirectory(atPath:folder.appendingPathComponent("reflections/entries").path);precondition(entryFiles.count==2)
        let entryMode=try FileManager.default.attributesOfItem(atPath:firstEntry.path)[.posixPermissions] as! NSNumber;precondition(entryMode.intValue==0o600)
        try archive.save([:],reviews:[["id":"../../escape","date":"2026-10-26","text":"不得越界"]])
        precondition(!FileManager.default.fileExists(atPath:folder.appendingPathComponent("escape.md").path))
        print("通过：同日多条独立归档、修改本条不覆盖其他新旧复盘、改日期不重复建档、路径及权限保护")
        let success=Data(#"{"ok":true,"identity":"user","data":{"items":[]}}"#.utf8)
        let data=try LarkCLI.decode(stdout:success,stderr:Data(),status:0)
        precondition(data["items"] as? [String] == [])
        do { _ = try LarkCLI.decode(stdout:Data(),stderr:Data(#"{"ok":false,"error":{"code":193104}}"#.utf8),status:1);preconditionFailure("必须保留 API 错误码供范围拆分") }catch let error as APIError{precondition(error.code==193104)}
        do{_ = try LarkCLI.decode(stdout:Data("malformed".utf8),stderr:Data(),status:0);preconditionFailure("不能把无效数据当作空日历")}catch{}
        do{_ = try LarkCLI.decode(stdout:Data("{}".utf8),stderr:Data(),status:0);preconditionFailure("缺失成功信封不能清空日历")}catch{}
        do{_ = try LarkCLI.decode(stdout:Data(#"{"ok":true,"identity":"bot","data":{}}"#.utf8),stderr:Data(),status:0,requireUser:true);preconditionFailure("不能把机器人空日历当成本人日历")}catch{}
        print("通过：CLI 成功信封、错误码、无效返回及身份保护")
        let script=folder.appendingPathComponent("fake-cli")
        let source="""
        #!/usr/bin/env python3
        import json,sys
        args=sys.argv[1:]
        if args[:2]==['auth','status']:
            print(json.dumps({'identities':{'user':{'available':True,'status':'ready','scope':['calendar:calendar:readonly','offline_access']}}}))
        else:
            assert '--as' in args and args[args.index('--as')+1]=='user'
            assert args[:3] in [['calendar','calendars','list'],['calendar','events','instance_view']]
            params=json.loads(args[args.index('--params')+1])
            if args[1]=='calendars':
                assert params['page_size']==1000
                print(json.dumps({'ok':True,'identity':'user','data':{'calendar_list':[],'has_more':False}}))
            else:
                assert params['calendar_id']=='calendar/id with spaces'
                print(json.dumps({'ok':True,'identity':'user','data':{'items':[]}}))
        """
        try source.write(to:script,atomically:true,encoding:.utf8);try FileManager.default.setAttributes([.posixPermissions:0o700],ofItemAtPath:script.path)
        let cli=LarkCLI(executable:script)
        let status=await cli.status();precondition(status["ready"] as? Bool == true)
        _ = try await cli.get("calendar/v4/calendars",["page_size":"1000"])
        _ = try await cli.get("calendar/v4/calendars/calendar%2Fid%20with%20spaces/events/instance_view",["start_time":"1","end_time":"2"])
        print("通过：独立 CLI 进程、用户身份、参数类型、含特殊字符的日历 ID")
        let stubborn=folder.appendingPathComponent("stubborn-cli"),stubbornPID=folder.appendingPathComponent("stubborn.pid")
        let stubbornSource="""
        #!/usr/bin/env python3
        import os,signal,time
        signal.signal(signal.SIGTERM,signal.SIG_IGN)
        with open(\(String(reflecting:stubbornPID.path)),'w') as f: f.write(str(os.getpid()))
        while True: time.sleep(0.1)
        """
        try stubbornSource.write(to:stubborn,atomically:true,encoding:.utf8);try FileManager.default.setAttributes([.posixPermissions:0o700],ofItemAtPath:stubborn.path)
        let began=ProcessInfo.processInfo.systemUptime
        do{_ = try await LarkCLI(executable:stubborn).run([],timeout:0.4);preconditionFailure("忽略终止信号的 CLI 必须超时")}catch{precondition(error.localizedDescription.contains("超时"))}
        precondition(ProcessInfo.processInfo.systemUptime-began<3)
        if let pid=Int32(try String(contentsOf:stubbornPID,encoding:.utf8)){precondition(Darwin.kill(pid,0) == -1)}else{preconditionFailure("模拟进程未启动")}
        let inherited=folder.appendingPathComponent("inherited-cli"),childPID=folder.appendingPathComponent("inherited.pid")
        let inheritedSource="""
        #!/usr/bin/env python3
        import json,subprocess,sys
        child=subprocess.Popen([sys.executable,'-c','import time; time.sleep(10)'])
        with open(\(String(reflecting:childPID.path)),'w') as f: f.write(str(child.pid))
        print(json.dumps({'ok':True,'data':{'items':[]}}),flush=True)
        """
        try inheritedSource.write(to:inherited,atomically:true,encoding:.utf8);try FileManager.default.setAttributes([.posixPermissions:0o700],ofItemAtPath:inherited.path)
        defer{if let text=try? String(contentsOf:childPID,encoding:.utf8),let pid=Int32(text){_ = Darwin.kill(pid,SIGKILL)}}
        let inheritedBegan=ProcessInfo.processInfo.systemUptime
        let inheritedResult=try await LarkCLI(executable:inherited).run([],timeout:2)
        precondition(inheritedResult["items"] as? [String] == [] && ProcessInfo.processInfo.systemUptime-inheritedBegan<1.8)
        let noisy=folder.appendingPathComponent("noisy-cli")
        try "#!/usr/bin/env python3\nimport json,sys\nsys.stderr.write('x'*300000)\nprint(json.dumps({'ok':True,'data':{'text':'y'*300000}}))\n".write(to:noisy,atomically:true,encoding:.utf8)
        try FileManager.default.setAttributes([.posixPermissions:0o700],ofItemAtPath:noisy.path)
        let noisyResult=try await LarkCLI(executable:noisy).run([],timeout:5);precondition((noisyResult["text"] as? String)?.count==300000)
        try "#!/usr/bin/env python3\nimport sys\nsys.stdout.write('x'*(17*1024*1024))\n".write(to:noisy,atomically:true,encoding:.utf8)
        do{_ = try await LarkCLI(executable:noisy).run([],timeout:5);preconditionFailure("过大输出必须拒绝")}catch{precondition(error.localizedDescription.contains("过大"))}
        print("通过：CLI 忽略终止信号仍限时结束、继承管道不阻塞、大量双路输出完整读取、过大输出拒绝")
        let stateRoot=folder.appendingPathComponent("state-tests",isDirectory:true),stateFile=stateRoot.appendingPathComponent("state.json")
        let controller=AppController(storeURL:stateRoot);try controller.loadState();precondition(controller.state.isEmpty)
        try FileManager.default.createDirectory(at:stateRoot,withIntermediateDirectories:true)
        let validState:[String:Any]=["tasks":[["id":"t","title":"虚构原记录"]],"memos":[],"thoughts":[:],"futureSetting":"保留"]
        let validData=try JSONSerialization.data(withJSONObject:validState);try validData.write(to:stateFile)
        try controller.loadState();precondition(controller.state["futureSetting"] as? String == "保留")
        controller.financeStorageReady=true
        for malformed in ["{\"tasks\":[", "[]", "{\"tasks\":\"broken\"}","{\"memos\":[null]}","{\"hiddenCalendars\":{}}"] {
            let bytes=Data(malformed.utf8);try bytes.write(to:stateFile)
            do{try controller.loadState();preconditionFailure("损坏记录不得作为空数据加载")}catch{}
            do{try controller.saveState(["tasks":[]]);preconditionFailure("读取失败后不得覆盖原文件")}catch{}
            let kept=try Data(contentsOf:stateFile);precondition(kept==bytes && controller.state["futureSetting"] as? String == "保留")
        }
        try validData.write(to:stateFile);try controller.loadState()
        for invalid in [nil,"not-json","[]","{\"tasks\":\"broken\"}"] as [String?] {
            do{try controller.saveForTermination(invalid);preconditionFailure("退出不得忽略快照错误")}catch{}
            let kept=try Data(contentsOf:stateFile);precondition(kept==validData)
        }
        try controller.saveForTermination("{\"tasks\":[{\"id\":\"t\",\"title\":\"退出前最新内容\"}],\"thoughts\":{}}")
        let exitSaved=try Data(contentsOf:stateFile);precondition(String(data:exitSaved,encoding:.utf8)?.contains("退出前最新内容")==true)
        let blockedRoot=folder.appendingPathComponent("blocked-state");try Data("not a directory".utf8).write(to:blockedRoot)
        let blocked=AppController(storeURL:blockedRoot);blocked.financeStorageReady=true
        do{try blocked.saveForTermination("{\"tasks\":[]}");preconditionFailure("退出必须传播写入错误")}catch{}
        print("通过：损坏文件保留原件并禁止覆盖、旧数据与未知字段兼容、退出快照及写入失败传播、最新内容保存")
    }
}
