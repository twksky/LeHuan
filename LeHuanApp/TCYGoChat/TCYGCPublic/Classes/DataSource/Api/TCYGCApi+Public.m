//
//  GCApi+Public.m
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//

#import "GCApi+Public.h"
#import "GCApplicationProxy.h"
#import <AliyunOSSiOS/OSSService.h>
#import "MWCache+MemoryAndDisk.h"
#import "MWCache+Disk.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCDevice_MY7.h>
#import <GCPublic/GCDataBase.h>
#import "GCUrlConfigModel.h"
#import <CommonCrypto/CommonCrypto.h>
#if __has_include(<OpenSSL/evp.h>)
#import <OpenSSL/evp.h>
#import <OpenSSL/rand.h>
#elif __has_include(<openssl/evp.h>)
#import <openssl/evp.h>
#import <openssl/rand.h>
#else
#error "OpenSSL headers not found. Ensure OpenSSL-Universal is installed and visible to this target."
#endif

@implementation TCYGCApi (Public)

#pragma mark - AES-GCM Helpers
static NSData *gc_SHA256OfString(NSString *string) {
    NSData *input = [string dataUsingEncoding:NSUTF8StringEncoding];
    uint8_t hash[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(input.bytes, (CC_LONG)input.length, hash);
    return [NSData dataWithBytes:hash length:CC_SHA256_DIGEST_LENGTH];
}

static NSData *gc_AESGCMEncrypt(NSData *plainData, NSData *key32, NSData *fixedNonce12OrNil, NSData **outNonce12, NSData **outTag16, NSError **error) {
    uint8_t nonce[12];
    if (fixedNonce12OrNil && fixedNonce12OrNil.length == 12) {
        memcpy(nonce, fixedNonce12OrNil.bytes, 12);
    } else {
        // 确保随机数生成器已初始化
        RAND_poll();
        // 生成12字节（24位HEX）的随机nonce
        if (RAND_bytes(nonce, sizeof(nonce)) != 1) {
            if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-1 userInfo:@{NSLocalizedDescriptionKey:@"RAND_bytes failed"}];
            return nil;
        }
    }
    // 确保nonce被正确设置（12字节 = 24位HEX）
    NSData *nonceData = [NSData dataWithBytes:nonce length:sizeof(nonce)];
    if (outNonce12) *outNonce12 = nonceData;

    EVP_CIPHER_CTX *ctx = EVP_CIPHER_CTX_new();
    if (!ctx) {
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-2 userInfo:@{NSLocalizedDescriptionKey:@"EVP_CIPHER_CTX_new failed"}];
        return nil;
    }

    NSMutableData *cipher = [NSMutableData dataWithLength:plainData.length + 16];
    int len = 0, cipherLen = 0;
    BOOL ok = YES;

    do {
        if (EVP_EncryptInit_ex(ctx, EVP_aes_256_gcm(), NULL, NULL, NULL) != 1) { ok = NO; break; }
        if (EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_SET_IVLEN, (int)sizeof(nonce), NULL) != 1) { ok = NO; break; }
        if (EVP_EncryptInit_ex(ctx, NULL, NULL, (const unsigned char *)key32.bytes, nonce) != 1) { ok = NO; break; }

        if (EVP_EncryptUpdate(ctx, cipher.mutableBytes, &len, plainData.bytes, (int)plainData.length) != 1) { ok = NO; break; }
        cipherLen = len;

        if (EVP_EncryptFinal_ex(ctx, (unsigned char *)cipher.mutableBytes + cipherLen, &len) != 1) { ok = NO; break; }
        cipherLen += len;

        unsigned char tag[16];
        if (EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_GET_TAG, sizeof(tag), tag) != 1) { ok = NO; break; }
        if (outTag16) *outTag16 = [NSData dataWithBytes:tag length:sizeof(tag)];

        [cipher setLength:(NSUInteger)cipherLen];
    } while (0);

    EVP_CIPHER_CTX_free(ctx);

    if (!ok) {
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-3 userInfo:@{NSLocalizedDescriptionKey:@"AES-GCM encrypt failed"}];
        return nil;
    }
    return cipher;
}

// Hex string -> NSData (ignores spaces, allows lower/upper case)
static NSData *gc_dataFromHexString(NSString *hexString) {
    NSCharacterSet *whites = [NSCharacterSet whitespaceAndNewlineCharacterSet];
    NSString *clean = [[hexString componentsSeparatedByCharactersInSet:whites] componentsJoinedByString:@""];
    if (clean.length % 2 != 0) return nil;
    NSMutableData *data = [NSMutableData dataWithCapacity:clean.length/2];
    unsigned int byteVal = 0;
    for (NSUInteger i = 0; i < clean.length; i += 2) {
        NSString *byteStr = [clean substringWithRange:NSMakeRange(i, 2)];
        NSScanner *scanner = [NSScanner scannerWithString:byteStr];
        if (![scanner scanHexInt:&byteVal]) return nil;
        uint8_t b = (uint8_t)byteVal;
        [data appendBytes:&b length:1];
    }
    return data;
}

// 支持 AES-128 和 AES-256 的加密函数
static NSData *gc_AESGCMEncryptWithKeySize(NSData *plainData, NSData *key, int keySizeBytes, NSData *fixedNonce12OrNil, NSData **outNonce12, NSData **outTag16, NSError **error) {
    uint8_t nonce[12];
    if (fixedNonce12OrNil && fixedNonce12OrNil.length == 12) {
        memcpy(nonce, fixedNonce12OrNil.bytes, 12);
    } else {
        // 确保随机数生成器已初始化
        RAND_poll();
        // 生成12字节（24个HEX字符）的随机nonce
        if (RAND_bytes(nonce, sizeof(nonce)) != 1) {
            if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-1 userInfo:@{NSLocalizedDescriptionKey:@"RAND_bytes failed"}];
            return nil;
        }
    }
    // 确保nonce被正确设置（12字节 = 24个HEX字符）
    NSData *nonceData = [NSData dataWithBytes:nonce length:sizeof(nonce)];
    if (outNonce12) *outNonce12 = nonceData;

    EVP_CIPHER_CTX *ctx = EVP_CIPHER_CTX_new();
    if (!ctx) {
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-2 userInfo:@{NSLocalizedDescriptionKey:@"EVP_CIPHER_CTX_new failed"}];
        return nil;
    }

    const EVP_CIPHER *cipher_type = NULL;
    if (keySizeBytes == 16) {
        cipher_type = EVP_aes_128_gcm();
    } else if (keySizeBytes == 32) {
        cipher_type = EVP_aes_256_gcm();
    } else {
        EVP_CIPHER_CTX_free(ctx);
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-4 userInfo:@{NSLocalizedDescriptionKey:@"Unsupported key size"}];
        return nil;
    }

    NSMutableData *cipher = [NSMutableData dataWithLength:plainData.length + 16];
    int len = 0, cipherLen = 0;
    BOOL ok = YES;

    do {
        if (EVP_EncryptInit_ex(ctx, cipher_type, NULL, NULL, NULL) != 1) { ok = NO; break; }
        if (EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_SET_IVLEN, (int)sizeof(nonce), NULL) != 1) { ok = NO; break; }
        if (EVP_EncryptInit_ex(ctx, NULL, NULL, (const unsigned char *)key.bytes, nonce) != 1) { ok = NO; break; }

        if (EVP_EncryptUpdate(ctx, cipher.mutableBytes, &len, plainData.bytes, (int)plainData.length) != 1) { ok = NO; break; }
        cipherLen = len;

        if (EVP_EncryptFinal_ex(ctx, (unsigned char *)cipher.mutableBytes + cipherLen, &len) != 1) { ok = NO; break; }
        cipherLen += len;

        unsigned char tag[16];
        if (EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_GET_TAG, sizeof(tag), tag) != 1) { ok = NO; break; }
        if (outTag16) *outTag16 = [NSData dataWithBytes:tag length:sizeof(tag)];

        [cipher setLength:(NSUInteger)cipherLen];
    } while (0);

    EVP_CIPHER_CTX_free(ctx);

    if (!ok) {
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-3 userInfo:@{NSLocalizedDescriptionKey:@"AES-GCM encrypt failed"}];
        return nil;
    }
    return cipher;
}

// AES-GCM解密函数（支持AES-128和AES-256）
static NSData *gc_AESGCMDecryptWithKeySize(NSData *cipherData, NSData *key, int keySizeBytes, NSData *nonce12, NSData *tag16, NSError **error) {
    if (!cipherData || !key || !nonce12 || !tag16) {
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-5 userInfo:@{NSLocalizedDescriptionKey:@"Invalid parameters for decryption"}];
        return nil;
    }
    
    if (nonce12.length != 12 || tag16.length != 16) {
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-6 userInfo:@{NSLocalizedDescriptionKey:@"Invalid nonce or tag length"}];
        return nil;
    }
    
    EVP_CIPHER_CTX *ctx = EVP_CIPHER_CTX_new();
    if (!ctx) {
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-2 userInfo:@{NSLocalizedDescriptionKey:@"EVP_CIPHER_CTX_new failed"}];
        return nil;
    }
    
    const EVP_CIPHER *cipher_type = NULL;
    if (keySizeBytes == 16) {
        cipher_type = EVP_aes_128_gcm();
    } else if (keySizeBytes == 32) {
        cipher_type = EVP_aes_256_gcm();
    } else {
        EVP_CIPHER_CTX_free(ctx);
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-4 userInfo:@{NSLocalizedDescriptionKey:@"Unsupported key size"}];
        return nil;
    }
    
    NSMutableData *plain = [NSMutableData dataWithLength:cipherData.length];
    int len = 0, plainLen = 0;
    BOOL ok = YES;
    
    do {
        if (EVP_DecryptInit_ex(ctx, cipher_type, NULL, NULL, NULL) != 1) { ok = NO; break; }
        if (EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_SET_IVLEN, 12, NULL) != 1) { ok = NO; break; }
        if (EVP_DecryptInit_ex(ctx, NULL, NULL, (const unsigned char *)key.bytes, nonce12.bytes) != 1) { ok = NO; break; }
        
        if (EVP_DecryptUpdate(ctx, plain.mutableBytes, &len, cipherData.bytes, (int)cipherData.length) != 1) { ok = NO; break; }
        plainLen = len;
        
        // 设置tag用于验证
        if (EVP_CIPHER_CTX_ctrl(ctx, EVP_CTRL_GCM_SET_TAG, 16, (void *)tag16.bytes) != 1) { ok = NO; break; }
        
        // 最终解密和验证
        if (EVP_DecryptFinal_ex(ctx, (unsigned char *)plain.mutableBytes + plainLen, &len) != 1) { ok = NO; break; }
        plainLen += len;
        
        [plain setLength:(NSUInteger)plainLen];
    } while (0);
    
    EVP_CIPHER_CTX_free(ctx);
    
    if (!ok) {
        if (error) *error = [NSError errorWithDomain:@"GCEncrypt" code:-7 userInfo:@{NSLocalizedDescriptionKey:@"AES-GCM decrypt failed (possibly invalid tag)"}];
        return nil;
    }
    return plain;
}

// Deterministic test helper: 按配置测试AES-GCM加密
// 配置：GCM模式，256位密钥（TEXT格式），zero padding，nonce在头部
+ (NSString *)gc_debugEncryptString:(NSData *)rowData secret:(NSString *)secret {
    NSData *plainData = rowData;
    
    // 配置：密钥格式是TEXT，直接使用Secret的UTF-8编码作为密钥
    NSData *keyData = [secret dataUsingEncoding:NSUTF8StringEncoding];
    int keySizeBytes = (int)keyData.length;
    GCLog(@"🔐 Config: Key format=TEXT, Key length=%d bytes", keySizeBytes);
    GCLog(@"🔐 Secret: '%@' → UTF-8 → %d bytes", secret, keySizeBytes);
    
    // 配置：Nonce格式是HEX，Nonce位置在头部（随机生成）
    // 传入nil表示使用随机nonce
    GCLog(@"🔐 Config: Nonce=random (HEX, 12 bytes), Nonce position=header");
    
    // AES-GCM加密（使用随机nonce），根据密钥长度选择AES-128或AES-256
    NSError *err = nil; NSData *nonce12 = nil; NSData *tag16 = nil;
    NSData *cipher = gc_AESGCMEncryptWithKeySize(plainData, keyData, keySizeBytes, nil, &nonce12, &tag16, &err);
    if (!cipher) {
        return [NSString stringWithFormat:@"<encrypt error: %@>", err.localizedDescription ?: @"unknown"];
    }
    
    // 验证nonce是否已生成（12字节 = 24个HEX字符）
    if (nonce12 && nonce12.length == 12) {
        NSMutableString *nonceHex = [NSMutableString string];
        for (NSUInteger i = 0; i < nonce12.length; i++) {
            [nonceHex appendFormat:@"%02X", ((uint8_t *)nonce12.bytes)[i]];
        }
        GCLog(@"🔐 Generated Nonce (24 HEX chars): %@", nonceHex);
    } else {
        GCLog(@"🔐 ERROR: Nonce is nil or invalid length: %lu", (unsigned long)(nonce12 ? nonce12.length : 0));
    }
    
    // 配置：nonce位置在头部，所以输出格式是 [nonce | ciphertext | tag]
    NSMutableData *fullOut = [NSMutableData dataWithCapacity:(nonce12.length + cipher.length + tag16.length)];
    [fullOut appendData:nonce12]; [fullOut appendData:cipher]; [fullOut appendData:tag16];
    NSString *b64Full = [fullOut base64EncodedStringWithOptions:0];
    
    GCLog(@"🔐 Result: %@", b64Full);
    
    return b64Full;
}

// 内部辅助方法：执行实际的解密操作
+ (UIImage *)gc_deEncryptStringInternal:(NSString *)urlstr secret:(NSString *)secret {
    // 1. 从URL异步下载txt文件（使用URLSession避免主线程阻塞）
    NSURL *url = [NSURL URLWithString:urlstr];
    if (!url) {
        GCLog(@"🔓 ERROR: Invalid URL: %@", urlstr);
        return nil;
    }
    
    __block NSData *txtData = nil;
    __block NSError *downloadError = nil;
    dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
    
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if (error) {
            downloadError = error;
        } else {
            txtData = data;
        }
        dispatch_semaphore_signal(semaphore);
    }];
    [task resume];
    
    // 等待异步下载完成
    dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
    
    if (downloadError) {
        GCLog(@"🔓 ERROR: Failed to download file from URL: %@, error: %@", urlstr, downloadError.localizedDescription);
        return nil;
    }
    
    if (!txtData || txtData.length == 0) {
        GCLog(@"🔓 ERROR: Downloaded data is empty from URL: %@", urlstr);
        return nil;
    }
    
    // 2. 读取Base64字符串（txt文件内容）
    NSString *base64String = [[NSString alloc] initWithData:txtData encoding:NSUTF8StringEncoding];
    if (!base64String || base64String.length == 0) {
        GCLog(@"🔓 ERROR: Failed to read Base64 string from file");
        return nil;
    }
    
    // 去除可能的空白字符
    base64String = [base64String stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    // 3. Base64解码得到 [nonce(12) | ciphertext | tag(16)]
    NSData *encryptedData = [[NSData alloc] initWithBase64EncodedString:base64String options:0];
    if (!encryptedData || encryptedData.length < 28) { // 至少12(nonce) + 1(ciphertext) + 16(tag) = 29
        GCLog(@"🔓 ERROR: Invalid Base64 data or too short (length: %lu)", (unsigned long)(encryptedData ? encryptedData.length : 0));
        return nil;
    }
    
    // 4. 提取nonce（前12字节）、ciphertext（中间）、tag（后16字节）
    NSData *nonce12 = [encryptedData subdataWithRange:NSMakeRange(0, 12)];
    NSData *tag16 = [encryptedData subdataWithRange:NSMakeRange(encryptedData.length - 16, 16)];
    NSData *ciphertext = [encryptedData subdataWithRange:NSMakeRange(12, encryptedData.length - 12 - 16)];
    
    GCLog(@"🔓 Decrypting - Nonce length: %lu, Ciphertext length: %lu, Tag length: %lu", 
          (unsigned long)nonce12.length, (unsigned long)ciphertext.length, (unsigned long)tag16.length);
    
    // 5. 直接使用Secret的UTF-8编码作为密钥（与加密方式一致）
    NSData *keyData = [secret dataUsingEncoding:NSUTF8StringEncoding];
    int keySizeBytes = (int)keyData.length;
    
    // 6. AES-GCM解密，根据密钥长度选择AES-128或AES-256
    NSError *decErr = nil;
    NSData *plainData = gc_AESGCMDecryptWithKeySize(ciphertext, keyData, keySizeBytes, nonce12, tag16, &decErr);
    if (!plainData) {
        GCLog(@"🔓 ERROR: Decryption failed: %@", decErr.localizedDescription ?: @"unknown");
        return nil;
    }
    
    // 7. 转换NSData为UIImage
    UIImage *image = [UIImage imageWithData:plainData];
    if (!image) {
        GCLog(@"🔓 ERROR: Failed to create UIImage from decrypted data (length: %lu)", (unsigned long)plainData.length);
        return nil;
    }
    
    GCLog(@"🔓 Successfully decrypted image - Size: %.0fx%.0f", image.size.width, image.size.height);
    return image;
}

+ (UIImage *)gc_deEncryptString:(NSString *)urlstr secret:(NSString *)secret {
    if (!urlstr || !secret) {
        GCLog(@"🔓 ERROR: Invalid parameters - urlstr or secret is nil");
        return nil;
    }
    
    // 如果当前在主线程，在后台线程执行以避免阻塞主线程
    if ([NSThread isMainThread]) {
        __block UIImage *result = nil;
        dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            result = [self gc_deEncryptStringInternal:urlstr secret:secret];
            dispatch_semaphore_signal(semaphore);
        });
        dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
        return result;
    }
    
    // 如果已经在后台线程，直接调用内部方法
    return [self gc_deEncryptStringInternal:urlstr secret:secret];
}

#pragma mark - 获取域名配置
- (void)getUrlConfig {
    
//    [GCApi gc_deEncryptString:@"https://video.gzshik.com/image/DB9FCCE38CB231CF1B876A3454059B56.txt" secret:@"c71f084a3fea4a94835cafb590248448"];
    

    NSString *envValue = @"";
#if DEBUG
    envValue = GoChat.isAppReviewing ? @"audit" : @"debug";
#else
    envValue = GoChat.isAppReviewing ? @"audit" : @"Realease";
#endif
    
//    switch (MWCache.environment) {
//        case <#constant#>:
//            <#statements#>
//            break;
//
//        default:
//            break;
//    }
    NSDictionary *param = @{@"env" :envValue};
   // [[[self makeUrl:@"/config"] makeParameters:param] GET];
    [[[self makeUrl:@"/scheme/tcznjy"] makeParameters:param] GET];
}


#pragma mark - 获取全局配置
/// 获取全局配置
- (void)getGlobalConfig {
    
    [[[self makeReqOp:(GCReqOp_GlobalConfig)] makeWillSuccessHandler:^(MWResponseModel *response) {
            
        // 保存配置到本地
        GCGlobalConfigModel *model = response.data;
        model.isUpdateSuccess = YES;
        MWCache.globalConfig = model;
        Global_F_triggerTopNum = model.triggerTopNum;
        // 通知
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RecieveGlobalConfigSuccess object:nil];
    }] SOCKET];
}


#pragma mark - 活动助手消息

- (void)getAssistantMessageList {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [[[[[self makeReqOp:GCReqOp_AssistanMessageList] makeSuccessHandler:^(MWResponseModel *response) {
            int64_t helperId = MWCache.globalConfig.helper.userId == 0 ? -1001 : MWCache.globalConfig.helper.userId;
            NSMutableArray *insertMsgs = [NSMutableArray new];
            NSMutableArray *delMsgs = [NSMutableArray new];
            for (GCAssistantMessageContent *content in response.data) {
                GCMessage *msgDb = [GCDatabase getMessageWithContentId:content.contentId msgType:GCMessageType_Assistant];
                ///需要刷新到消息
                if (msgDb && content.status == GCAssistantStatus_Sended) {
                    [GCDatabase deleteConversationMessages:@[msgDb] real:YES updateConversation:NO];
                    msgDb = nil;
                }

                ///msgDb空的且status正常则插入数据库
                if (!msgDb && content.status == GCAssistantStatus_Sended) {
                    GCMessage *msg = [GCMessage messageWithConversationType:GCConversationTypeChat conversationId:helperId from:helperId to:helperId content:content];
                    msg.timestamp = content.sendTime;
                    [insertMsgs addObject:msg];
                }
                ///msgDb存在的且status召回则删除数据库
                if (msgDb && content.status != GCAssistantStatus_Sended) {
                    [delMsgs addObject:msgDb];
                }
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                if (delMsgs.count) [GCDatabase deleteConversationMessages:delMsgs real:YES updateConversation:YES];
                if (insertMsgs.count)  [GCDatabase insertConversationMessages:insertMsgs];
            });
        }] makeDataClass:GCAssistantMessageContent.class] makeDataKeyPath:@"data.list"] SOCKET];
    });
}

#pragma mark - OSS
/// 获取OSS配置
- (void)getOssConfig {
    
    [[[[self makeReqOp:(GCReqOp_OssConfig)] makeWillSuccessHandler:^(MWResponseModel *response) {
                
        // 保存配置到本地
        GCOssModel *model = response.data;
        int64_t systemUptime = QX9_GCDevice_MY7.getSystemUptime;
        model.serviceTime_diff_systemUptime = model.serverTime - systemUptime;
        model.localTime_diff_systemUptime = NSDate.timeInterval - systemUptime;
        model.isUpdateSuccess = YES;
        MWCache.ossConfig = model;
            
    }] makeDataClass:GCOssModel.class] SOCKET];
}

/// 获取bucketModel
//+ (GCOssBucketModel *)bucketModelForType:(GCOssBucketType)type {
//    NSArray *buckets = MWCache.ossConfig.ossConfig.buckets;
//    for (GCOssBucketModel *bucket in buckets) {
//        if (bucket.type == type) {
//            return bucket;
//        }
//    }
//    return nil;
//}

/*
+ (GCOssBucketModel *)getImgBucket
{
    NSArray *buckets = MWCache.ossConfig.ossConfig.buckets;
    GCOssBucketModel *rBucket = nil;
    
    for (GCOssBucketModel *bucket in buckets) {
        if (bucket.image) {
            rBucket = bucket;
            break;
        }
    }
    if(rBucket == nil){
        rBucket = GCOssBucketModel.new;
        rBucket.bucket = @"forever-pic";
        rBucket.endpoint = @"oss-cn-guangzhou.aliyuncs.com";
        rBucket.domain = @"https://oss-pic.qianxungz.com/";
    }
    
    return rBucket;
}*/

/*
+ (GCOssBucketModel *)getOtherBucket
{
    NSArray *buckets = MWCache.ossConfig.ossConfig.buckets;
    GCOssBucketModel *rBucket = nil;
    
    for (GCOssBucketModel *bucket in buckets) {
        if (!bucket.image) {
            rBucket = bucket;
            break;
        }
    }
    if(rBucket == nil){
        rBucket = GCOssBucketModel.new;
        rBucket.bucket = @"forever-cdn";
        rBucket.endpoint = @"oss-cn-guangzhou.aliyuncs.com";
        rBucket.domain = @"https://oss-cdn.gxdaoqi.com/";
    }
    
    return rBucket;
}*/


/// 获取bucketModel
/*
+ (GCOssBucketModel *)bucketModelForType:(GCFileType)fileType {
   
    if(fileType == GCFileTypeImage || fileType == GCFileTypeVideoImage){
        
        return [self getImgBucket];
    }

    return [self getOtherBucket];
}*/

/// 获取bucketModel
+ (GCOssBucketModel *)bucketModelForType:(GCOssBucketType)type {
    if (type == GCOssBucketType_Image_fen) {
        type = GCOssBucketType_Image;
    }
    NSArray *buckets = MWCache.ossConfig.ossConfig.buckets;
    for (GCOssBucketModel *bucket in buckets) {
        if (bucket.type == type) {
            return bucket;
        }
    }
    return nil;
}


/// 获取Client
static OSSClient *_client;
+ (OSSClient *)client {
    if (!_client) {
        GCOssModel *model = MWCache.ossConfig;
        id <OSSCredentialProvider> credential = [[OSSStsTokenCredentialProvider alloc] initWithAccessKeyId:model.ossConfig.token.accessKeyID secretKeyId:model.ossConfig.token.accessKeySecret  securityToken:model.ossConfig.token.token];
        OSSClientConfiguration *conf = [OSSClientConfiguration new];
        conf.maxRetryCount = 3; // 网络请求遇到异常失败后的重试次数
        conf.timeoutIntervalForRequest = 30; // 网络请求的超时时间
        conf.timeoutIntervalForResource = 1 * 60 * 60; // 允许资源传输的最长时间
        //NSString *ossEndPoint = @"https://oss-cn-beijing.aliyuncs.com";
        NSString *ossEndPoint = @"http://oss-cn-guangzhou.aliyuncs.com";
        
        _client = [[OSSClient alloc] initWithEndpoint:ossEndPoint credentialProvider:credential clientConfiguration:conf];
    }
    return _client;
}

/// 根据文件类型返回后缀
+ (NSString *)pathExtensionWithFileType:(GCFileType)type {
    switch (type) {
        case GCFileTypeImagefen:
            return @"";
            
        case GCFileTypeImage:
            return @".jpg";
            
        case GCFileTypeVoice:
            return @".wav";
        
        case GCFileTypeVideo:
            return @".mp4";
            
        default:
            return @"";;
    }
}

/// 上传单个文件+Secret
+ (void)uploadFileWithSecret:(NSString *)Secret Data:(NSData *)data filePath:(NSString *)filePath fileType:(GCFileType)fileType bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion{
    // Secret是密钥：若存在，则对数据执行 AES-GCM(Secret->SHA256 作为 key) 加密并 Base64，再上传
    if (Secret.length>0) {
        NSData *rawData = data;
        if (!rawData) {
            // 若 data 不存在，则从 filePath 读取图片并转为 NSData（优先 JPEG，再退 PNG）
            UIImage *image = [UIImage imageWithContentsOfFile:filePath];
            if (image) {
                rawData = UIImageJPEGRepresentation(image, 0.9);
                if (!rawData) {
                    rawData = UIImagePNGRepresentation(image);
                }
            } else if (filePath.length) {
                // 非图片等其他文件，直接读取原始数据
                rawData = [NSData dataWithContentsOfFile:filePath];
            }
        }

        if (!rawData.length) {
            MWResponseModel *resp = MWResponseModel.new;
            resp.code = GCResponseCodeInvalidAttachment;
            if (completion) completion(resp);
            return;
        }

        NSString *base64 = [GCApi gc_debugEncryptString:rawData secret:Secret];
        NSData *finalData = [base64 dataUsingEncoding:NSUTF8StringEncoding];

        // 写入临时 txt 文件再上传
        NSString *tmpDir = NSTemporaryDirectory();
        NSString *fileName = [NSString stringWithFormat:@"gc_enc_%@.txt", NSUUID.UUID.UUIDString.lowercaseString];
        NSString *tmpPath = [tmpDir stringByAppendingPathComponent:fileName];
        NSError *writeErr = nil;
        BOOL wrote = [finalData writeToFile:tmpPath options:NSDataWritingAtomic error:&writeErr];
        if (!wrote) {
            MWResponseModel *resp = MWResponseModel.new;
            resp.code = GCResponseCodeAttachmentUploadFailed;
            resp.error = writeErr;
            if (completion) completion(resp);
            return;
        }
        [GCApi uploadFileWithData:nil filePath:tmpPath fileType:GCFileTypeImagefen bucketType:bucketType progress:progress completion:completion];
    } else {
        [GCApi uploadFileWithData:data filePath:filePath fileType:fileType bucketType:bucketType progress:progress completion:completion];
    }
}

/// 上传单个文件
+ (void)uploadFileWithData:(NSData *)data filePath:(NSString *)filePath fileType:(GCFileType)fileType bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion {
    
    MWResponseModel *response = MWResponseModel.new;

    if (!filePath.length && !data.length) {
        response.code = GCResponseCodeInvalidAttachment;
        if (completion) completion(response);
        return;
    }
    
    // 未请求到配置信息 或 token过期，需要先请求配置信息
    GCOssModel *model = MWCache.ossConfig;
    if (!model.ossConfig || model.ossConfig.isExpired) {
        _client = nil;
        [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                if (!MWCache.ossConfig.ossConfig.isExpired) {
                    [self uploadFileWithData:data filePath:filePath fileType:fileType bucketType:bucketType progress:progress completion:completion];
                } else {
                    response.code = GCResponseCodeError_88001;
                    response.msg = GCKey_UnknownError;
                    if (completion) completion(response);
                }
            } else {
                if (completion) completion(response);
            }
        }] getOssConfig];
        return;
    }
    
    // bucketModel
    GCOssBucketModel *bucketModel = [self bucketModelForType:bucketType];
    NSString *fileName = data ? [OSSUtil dataMD5String:data] : [OSSUtil fileMD5String:filePath];
    if (!fileName) {
        response.code = GCResponseCodeInvalidAttachment;
        if (completion) completion(response);
        return;
    }

    // put
    OSSPutObjectRequest *put = [OSSPutObjectRequest new];
    put.bucketName = bucketModel.bucket;
    NSString *pathExtension = filePath.pathExtension;
    if (!pathExtension.length) {
        pathExtension = [self pathExtensionWithFileType:fileType];
    } else {
        pathExtension = [NSString stringWithFormat:@".%@", pathExtension];
    }
    put.objectKey = [NSString stringWithFormat:@"%@/%@%@", bucketModel.dir, fileName, pathExtension];
    if (data.length) {
        put.uploadingData = data; // 直接上传NSData
    } else if (filePath.length) {
        put.uploadingFileURL = [NSURL fileURLWithPath:filePath];
    }
    if (progress) {
        put.uploadProgress = ^(int64_t bytesSent, int64_t totalByteSent, int64_t totalBytesExpectedToSend) {
            // 指定当前上传长度、当前已经上传总长度、待上传的总长度。
            progress(1.f * totalByteSent / totalBytesExpectedToSend);
        };
    }
    
    // putTask上传
    OSSTask *putTask = [self.client putObject:put];
    [putTask continueWithBlock:^id(OSSTask *task) {
        //response.data = [NSString stringWithFormat:@"%@%@%@", bucketModel.domain, [bucketModel.domain hasSuffix:@"/"] ? @"" : @"/", put.objectKey];
        
        NSString *realDomain = MWCache.ossConfig.ossConfig.domain;
        response.data = [NSString stringWithFormat:@"%@%@%@", realDomain, [realDomain hasSuffix:@"/"] ? @"" : @"/", put.objectKey];
        if (!task.error) {
            GCLog(@"消息附件上传成功:%@", response.data);
            response.code = GCResponseCodeSuccess;
        } else {
            GCLog(@"消息附件上传失败，过期： %d \n error : %@" , MWCache.ossConfig.ossConfig.isExpired, task.error);
            response.error = task.error;
            response.code = GCResponseCodeAttachmentUploadFailed;
            // 如果Socket没问题，这里重置下client，下次上传重新获取
            if (GCModuleService.isSocketLoggedIn) _client = nil;
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(response);
            });
        }
        return nil;
    }];
}

/// 并发上传多个文件，必须同个类型的文件
+ (void)uploadFilesWithDataArray:(NSArray <NSData *> *)dataArray filePathArray:(NSArray <NSString *> *)filePathArray fileType:(GCFileType)fileType bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion {
    
    BOOL isData = NO;
    NSArray *fileArray;
    if (dataArray.count) {
        isData = YES;
        fileArray = dataArray;
    } else if (filePathArray.count) {
        fileArray = filePathArray;
    } else {
        MWResponseModel *response = MWResponseModel.new;
        response.code = GCResponseCodeInvalidAttachment;
        if (completion) completion(response);
        return;
    }
    
    __block BOOL isSuccess = YES; // 是否上传成功
    NSMutableArray *responseArray = NSMutableArray.array; // 保存上传结果的数组
    dispatch_group_t group = dispatch_group_create();
    for (int i = 0; i < fileArray.count; i++) {
        dispatch_group_enter(group);
        id file = fileArray[i];
        [self uploadFileWithData:isData ? file : nil filePath:isData ? nil : file fileType:(fileType) bucketType:bucketType progress:i == 0 ? progress : nil completion:^(MWResponseModel *response) {
            [responseArray addObject:response];
            if (!response.isSuccess) isSuccess = NO;
            dispatch_group_leave(group);
        }];
    }
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (completion) {
            MWResponseModel *response = MWResponseModel.new;
            response.data = responseArray;
            response.code = isSuccess ? GCResponseCodeSuccess : GCResponseCodeAttachmentUploadFailed;
            completion(response);
        }
    });
}

/// 上传视频/封面图文件
+ (void)uploadVideoWithPath:(NSString *)filePath coverImagePath:(NSString *)coverImagePath bucketType:(GCOssBucketType)bucketType progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion {
    
    __block MWResponseModel *videoResponse;
    __block MWResponseModel *imageResponse;
    dispatch_group_t group = dispatch_group_create();
    dispatch_group_enter(group);
    [self uploadFileWithData:nil filePath:filePath fileType:(GCFileTypeVideo) bucketType:bucketType progress:progress completion:^(MWResponseModel *response) {
        videoResponse = response;
        dispatch_group_leave(group);
    }];
    
    dispatch_group_enter(group);
    [self uploadFileWithData:nil filePath:coverImagePath fileType:(GCFileTypeImage) bucketType:bucketType progress:nil completion:^(MWResponseModel *response) {
        imageResponse = response;
        dispatch_group_leave(group);
    }];
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (videoResponse.isSuccess && imageResponse.isSuccess) {
            if (completion) {
                videoResponse.data = @[videoResponse.data, imageResponse.data];
                completion(videoResponse);
            }
        } else {
            if (completion) completion(videoResponse.isSuccess ? imageResponse : videoResponse);
        }
    });
}


/// 上传日志文件
/// 上传日志文件
+ (void)uploadLogWithFilePath:(NSString *)filePath dateString:(NSString *)dateStr progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion {
    
    MWResponseModel *response = MWResponseModel.new;

    if (!filePath.length) {
        response.code = GCResponseCodeInvalidAttachment;
        if (completion) completion(response);
        return;
    }
    
    // 未请求到配置信息 或 token过期，需要先请求配置信息
    GCOssModel *model = MWCache.ossConfig;
    if (!model.ossConfig || model.ossConfig.isExpired) {
        _client = nil;
        [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                if (!MWCache.ossConfig.ossConfig.isExpired) {
                    [self uploadLogWithFilePath:filePath dateString:dateStr progress:progress completion:completion];
                } else {
                    response.code = GCResponseCodeError_88001;
                    response.msg = GCKey_UnknownError;
                    if (completion) completion(response);
                }
            } else {
                if (completion) completion(response);
            }
        }] getOssConfig];
        return;
    }
    
    // bucketModel
    GCOssBucketModel *bucketModel = [self bucketModelForType:GCOssBucketType_File];

    // put
    OSSPutObjectRequest *put = [OSSPutObjectRequest new];
    put.bucketName = bucketModel.bucket;
    put.objectKey = [NSString stringWithFormat:@"%@/%@/%@/%@.xlog",bucketModel.dir,@"log/ios",dateStr,[@(MWCache.user.userId).stringValue md5]];
    put.uploadingFileURL = [NSURL fileURLWithPath:filePath];
    if (progress) {
        put.uploadProgress = ^(int64_t bytesSent, int64_t totalByteSent, int64_t totalBytesExpectedToSend) {
            // 指定当前上传长度、当前已经上传总长度、待上传的总长度。
            progress(1.f * totalByteSent / totalBytesExpectedToSend);
        };
    }
    
    // putTask上传
    OSSTask *putTask = [self.client putObject:put];
    [putTask continueWithBlock:^id(OSSTask *task) {
        
        NSString *realDomain = MWCache.ossConfig.ossConfig.domain;
        
        response.data = [NSString stringWithFormat:@"%@%@%@", realDomain, [realDomain hasSuffix:@"/"] ? @"" : @"/", put.objectKey];
        
       // response.data = [NSString stringWithFormat:@"%@", put.objectKey];
        if (!task.error) {
            GCLog(@"日志上传成功:%@", response.data);
            response.code = GCResponseCodeSuccess;
        } else {
            GCLog(@"日志上传失败，过期： %d \n error : %@" , MWCache.ossConfig.ossConfig.isExpired, task.error);
            response.error = task.error;
            response.code = GCResponseCodeAttachmentUploadFailed;
            // 如果Socket没问题，这里重置下client，下次上传重新获取
            if (GCModuleService.isSocketLoggedIn) _client = nil;
        }
        if (completion) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(response);
            });
        }
        return nil;
    }];
}

#pragma mark - app配置信息

- (void)appConfigUpdate
{
    [[self makeReqOp:(GCReqOp_AppConfigUpdate)] SOCKET];
}


- (void)appConfigQuery{
    [[self makeReqOp:(GCReqOp_AppConfigQuery)] SOCKET];
}

#pragma mark - 设置极光推送别名
- (void)setUroraAliasReq:(NSString *)registrationId
{
    if(!registrationId && registrationId.length <=0){
        return;
    }
    [[[self makeParameters:@{@"registrationId":registrationId}] makeReqOp:(GCReqOp_SetUroraAlias)] SOCKET];
}


#pragma mark - 一键搭讪

- (void)getOneKeyAccostList
{
    [[self makeReqOp:GCReqOp_ChatUpOnceList] SOCKET];
}

- (void)requestOneKeyAccost:(NSArray *)userIds
{
    [[[self makeParameters:@{@"userIds":userIds}] makeReqOp:GCReqOp_ChatUpOnce] SOCKET];
}


- (void)requestOneKeyAccostInIM
{
    [[self makeReqOp:GCReqOp_IMChatUpOnce] SOCKET];
    
}


#pragma mark - 获取视频卡、语音卡、聊天卡信息

- (void)requestFreeCardInfo
{
    [[self makeReqOp:GCReqOp_FreeCardInfo] SOCKET];
}

// 获取首页活动banner数据
- (void)requetActivityInfo
{
    [[self makeReqOp:GCReqOp_GetActivityInfo] SOCKET];
}


// type 1: qq登录 手机登录 、微信登录 注册
- (void)uploadYiRiskToken:(NSString *)riskToken
                     type:(int32_t)tokeType
{
    NSDictionary *param = @{
        @"token" :riskToken ?: @"",
        @"kind" : @(tokeType)
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_SubmitYiduRisk)] SOCKET];
}

@end
