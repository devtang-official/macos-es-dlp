//
//  main.m
//  mini-eslogger
//
//  Created by devtang on 8/6/26.
//

#import <Foundation/Foundation.h>
#import <EndpointSecurity/EndpointSecurity.h>
#import <bsm/libbsm.h>

// es_string_token_t(길이 + 포인터, NULL 미보장) -> NSString 안전 변환
static NSString *tok(const es_string_token_t *t) {
    if (!t || t->length == 0 || t->data == NULL) return @"";
    
    return [[NSString alloc] initWithBytes:t->data length:t->length encoding:NSUTF8StringEncoding] ? : @"";
}

// 이벤트 하나가 올 때마다 호출되는 실제 처리
static void handle(es_client_t *client, const es_message_t *msg) {
    const es_process_t *p = msg->process;   // 파일 이벤트 주체
    pid_t pid = audit_token_to_pid(p->audit_token);     // pid는 토큰에서 유도
    NSString *proc = [tok(&p->executable->path) lastPathComponent];
    
    switch (msg->event_type) {
        case ES_EVENT_TYPE_NOTIFY_CREATE: {
            // create의 목적지 경로: 새 파일이면 dir+파일명, 기존파일이면 그 경로
            NSString *path;
            if (msg->event.create.destination_type == ES_DESTINATION_TYPE_NEW_PATH)
                path = [tok(&msg->event.create.destination.new_path.dir->path) stringByAppendingPathComponent:tok(&msg->event.create.destination.new_path.filename)];
            else
                path = tok(&msg->event.create.destination.existing_file->path);
            
            NSLog(@"[ES] CREATE pid=%d %@ -> %@", pid, proc, path);
            break;
        }
        case ES_EVENT_TYPE_NOTIFY_RENAME: {
            NSString *src = tok(&msg->event.rename.source->path);
            NSLog(@"[ES] RENAME pid=%d %@ (src %@)", pid, proc, src);
            break;
        }
        default:
            break;
    }
    
    // Notify 이벤트는 응답이 필요 없다 (Auth였다면 여기서 es_respond_* 호출)
}

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        es_client_t *client = NULL;
        es_new_client_result_t r = es_new_client(&client, ^(es_client_t *c, const es_message_t *m) {
            handle(c, m);
        });
        
        if (r != ES_NEW_CLIENT_RESULT_SUCCESS) {
            NSLog(@"[ES] es_new_client failed: %d (1=kind of NOT_ENTITLED, root/FDA check!", r);
            return 1;
        }
        
        es_event_type_t ev[] = { ES_EVENT_TYPE_NOTIFY_CREATE, ES_EVENT_TYPE_NOTIFY_RENAME };
        if (es_subscribe(client, ev, sizeof(ev)/sizeof(ev[0])) != ES_RETURN_SUCCESS) {
            NSLog(@"[ES] es_subscribe failed");
            es_delete_client(client);
            return 1;
        }
        NSLog(@"[ES] mini-eslogger start - create/rename subscribe on");
        dispatch_main();
    }
    return EXIT_SUCCESS;
}
