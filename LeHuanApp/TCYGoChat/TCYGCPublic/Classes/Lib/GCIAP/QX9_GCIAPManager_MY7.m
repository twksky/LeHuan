//
//  GCIAPManager.m
//  GCPublic
//
//  Created by xqh on 2022/1/22.
//

#import "QX9_GCIAPManager_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <sys/stat.h>
#import <dlfcn.h>
#import <mach-o/dyld.h>

#define GCIAPErrorDomain @"com.mostone.GCIAPError"

static inline NSError *GCIAPError(NSInteger code,NSString *reason) {
    return [NSError errorWithDomain:GCIAPErrorDomain code:(code) userInfo:@{NSLocalizedDescriptionKey : (reason)}];
}


typedef void (^GCIAPProductsResponseBlock)(SKProductsRequest* request , SKProductsResponse* response);


static Class <QX9_GCIAPManagerDelegate_MY7> _delegate;

@interface QX9_GCIAPManager_MY7 ()<SKPaymentTransactionObserver, SKProductsRequestDelegate>

@property (nonatomic,copy) GCIAPProductsResponseBlock requestProductsBlock;
@property (nonatomic,copy) GCIAPResponseBlock responseBlock;

@property (nonatomic, strong) GCIAPManagerModel *iapModel;

@property (nonatomic,strong) SKProductsRequest *request;

@end

@implementation QX9_GCIAPManager_MY7


+ (instancetype)defaultManager
{
    static QX9_GCIAPManager_MY7* _instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [[QX9_GCIAPManager_MY7 alloc] init];
    });
    
    return _instance;
}

+ (void)setDelegate:(Class<QX9_GCIAPManagerDelegate_MY7>)delegate {
    _delegate = delegate;
}
+ (Class<QX9_GCIAPManagerDelegate_MY7>)delegate {
    return _delegate;
}

+ (void)addTransactionObserver {
    //添加支付结果回调监听(这样中途异常没有结束的单子，下次在进来，就会有直接继续上次没有结束的交易)
    [[SKPaymentQueue defaultQueue] addTransactionObserver:[QX9_GCIAPManager_MY7 defaultManager]];
}

+ (void)removeTransactionObserver {
    [[SKPaymentQueue defaultQueue] removeTransactionObserver: [QX9_GCIAPManager_MY7 defaultManager]];
}


#pragma mark - set

- (GCIAPManagerModel *)iapModel {
    if (!_iapModel) {
        _iapModel = [GCIAPManagerModel new];
    }
    return _iapModel;
}

#pragma mark -

- (void)buyWithType:(GCIAPProductType)type orderID:(NSString *)orderId productID:(NSString *)productId respone:(GCIAPResponseBlock)block {
 
    self.responseBlock = block;
    
    if (!QX9_GCIAPManager_MY7.delegate || ![QX9_GCIAPManager_MY7.delegate respondsToSelector:@selector(paySuccessToCheckFromService:checkServiceCallBack:)]) {
        NSAssert(NO, @"必须先实现GCIAPManager代理,防止漏单");
        return;
    }

    if ([self checkExistingOrderWithType:type productID:productId]) {
        NSLog(@"-【IAPManager】- 验证未完成订单");
        return;
    }
    

    if (!orderId.length || !productId.length) {
        if (self.responseBlock) {
            self.responseBlock(NO,nil,GCIAPError(GCIAPErrorCodeCommon, @"orderID/productID can not be nil"),nil);
        }
        return;
    }

#ifdef DEBUG
    
#else
    if ([QX9_GCIAPManager_MY7 isJailDevice]) {
        if (self.responseBlock)  self.responseBlock(NO,nil,GCIAPError(GCIAPErrorCodeCommon, @"不允许程序内付费购买，该设备为越狱设备"),nil);
        return;
    }
#endif
    
    if (![self isAuthorizedForPayments]) {
//        NSLog(@"不允许程序内付费购买，手机没有打开程序内付费购买");
       if (self.responseBlock)  self.responseBlock(NO,nil,GCIAPError(GCIAPErrorCodeCommon, @"不允许程序内付费购买，手机没有打开程序内付费购买"),nil);
        return;
    }
    
    __weak typeof(self) weakSelf = self;
    [self requestProducts:@[productId] completion:^(SKProductsRequest *request, SKProductsResponse *response) {
        NSArray *product = response.products;
        if([product count] == 0){
            dispatch_async(dispatch_get_main_queue(), ^{
//                NSLog(@"无法获取商品信息，请重新尝试购买");
                !weakSelf.responseBlock?:weakSelf.responseBlock(NO,nil,GCIAPError(GCIAPErrorCodeCommon, @"无法获取商品信息，请重新尝试购买"),nil);
            });
            return;
        }
        
        SKProduct *p = nil;
        for(SKProduct *pro in product){
            if([pro.productIdentifier isEqualToString:productId]){
                p = pro;
                break;
            }
        }
        
    #if DEBUG
        NSLog(@"productID:%@", response.invalidProductIdentifiers);
        NSLog(@"产品付费数量:%lu",(unsigned long)[product count]);
        NSLog(@"description:%@",[p description]);
        NSLog(@"localizedTitle:%@",[p localizedTitle]);
        NSLog(@"localizedDescription:%@",[p localizedDescription]);
        NSLog(@"price:%@",[p price]);
        NSLog(@"productIdentifier:%@",[p productIdentifier]);
        NSLog(@"发送购买请求");
    #endif
        [weakSelf removeAllUncompleteTransactionsBeforeNewPurchase];

        weakSelf.iapModel.type = type;
        weakSelf.iapModel.productId = productId;
        weakSelf.iapModel.orderId = orderId;

        [weakSelf saveDataWithProductID:productId andType:type orderID:orderId];
        [weakSelf buy:p];
    }];
}


///验证是否存在未完成订单
- (BOOL)checkExistingOrderWithType:(GCIAPProductType)type productID:(NSString *)productId {
    if (!MWCache.iapTransactionInfo.allKeys.count) {
        return NO;
    }
    
    NSArray* transactions = [SKPaymentQueue defaultQueue].transactions;
    
    if (transactions.count >= 1) {

        for (NSInteger count = transactions.count; count > 0; count--) {
            
            SKPaymentTransaction* transaction = [transactions objectAtIndex:count-1];
            GCIAPManagerModel *model = [GCIAPManagerModel yy_modelWithJSON:[MWCache.iapTransactionInfo valueForKey:transaction.transactionIdentifier]];
            if (!model) {
                if (transaction.transactionState == SKPaymentTransactionStatePurchased||transaction.transactionState == SKPaymentTransactionStateRestored) {
                    [[SKPaymentQueue defaultQueue]finishTransaction:transaction];
                }
            } else {
                if (model.type == type && model.productId == productId && model.userId == MWCache.user.userId) {
                    __weak typeof(self) weakself = self;
                    if (self.responseBlock) {
                        self.responseBlock(NO, model, GCIAPError(GCIAPErrorCodeFailOrderExist, @"存在未完成订单，需重新跟服务端验证"), ^(BOOL isSuccess) {
                            if (isSuccess) {
                                [weakself clearSaveTransactionID:transaction.transactionIdentifier];
                                [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
                            }
                        });
                    } else {
                        
                        ///无block需代理
                        if ([QX9_GCIAPManager_MY7.delegate respondsToSelector:@selector(paySuccessToCheckFromService:checkServiceCallBack:)]) {
                            [QX9_GCIAPManager_MY7.delegate paySuccessToCheckFromService:model checkServiceCallBack:^(BOOL isSuccess) {
                                if (isSuccess) {
                                    [weakself clearSaveTransactionID:transaction.transactionIdentifier];
                                    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
                                }
                            }];
                        }
                    }
                    return YES;
                }
            }
        }
    } else {
        return NO;
    }
    return NO;
}

///临时保存当前内购前的临时数据
- (void)saveDataWithProductID:(NSString *)productId andType:(GCIAPProductType)type orderID:(NSString *)orderID {
    self.iapModel.userId = MWCache.user.userId;
    MWCache.iapModelJson = self.iapModel.yy_modelToJSONString;
}

///清理临时数据
- (void)clearSaveData {
    MWCache.iapModelJson = nil;
}

///存储 transactionID 、receiptString
- (void)saveTransactionInfoWithID:(NSString *)transactionID receiptString:(NSString *)receiptString {

    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithDictionary:MWCache.iapTransactionInfo];
    if (MWCache.iapModelJson) {
        self.iapModel = [GCIAPManagerModel yy_modelWithJSON:MWCache.iapModelJson];
    }
    self.iapModel.transactionID = transactionID;
    self.iapModel.receiptString = receiptString;
    [dict setValue:self.iapModel.yy_modelToJSONString forKey:transactionID];
    MWCache.iapTransactionInfo = dict.mutableCopy;
    [self clearSaveData];
}

- (void)updateTranscInfoWithID:(NSString *)transactionID receiptString:(NSString *)receiptString {
    self.iapModel = [GCIAPManagerModel yy_modelWithJSON:[MWCache.iapTransactionInfo valueForKey:transactionID]];
    self.iapModel.transactionID = transactionID;
    self.iapModel.receiptString = receiptString;
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithDictionary:MWCache.iapTransactionInfo];
    [dict setValue:self.iapModel.yy_modelToJSONString forKey:transactionID];
    MWCache.iapTransactionInfo = dict.mutableCopy;
}

- (void)clearSaveTransactionID:(NSString *)transactionID {
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithDictionary:MWCache.iapTransactionInfo];
    [dict removeObjectForKey:transactionID];
    MWCache.iapTransactionInfo = dict.mutableCopy;
    //del
}

///transaction  use for finish
- (void)checkTransction:(SKPaymentTransaction*)transaction receiptString:(NSString *)receiptString {
        
    //根据transactionID 判断当前交易是否存在
    GCIAPManagerModel *model = [GCIAPManagerModel yy_modelWithJSON:[MWCache.iapTransactionInfo valueForKey:transaction.transactionIdentifier]];
    if (!model) {
        //存储凭证
        [self saveTransactionInfoWithID:transaction.transactionIdentifier receiptString:receiptString];
    } else {
        //更新凭证
        [self updateTranscInfoWithID:transaction.transactionIdentifier receiptString:receiptString];
    }
        
    //TODO: 跟服务端验证
    [self checkFromServiceTransaction:transaction receiptString:receiptString];
}

- (void)checkFromServiceTransaction:(SKPaymentTransaction*)transaction receiptString:(NSString *)receiptString {
   
    GCIAPManagerModel *model = [GCIAPManagerModel yy_modelWithJSON:[MWCache.iapTransactionInfo valueForKey:transaction.transactionIdentifier]];
    if (model.userId != MWCache.user.userId) {
        if (self.responseBlock) {
            self.responseBlock(NO, model, GCIAPError(GCIAPErrorCodeCommon, @"用户不匹配"), nil);
        }
        return;
    }
    __weak typeof(self) weakself = self;
    if (self.responseBlock) {
        self.responseBlock(YES, model, nil, ^(BOOL isSuccess) {
            if (isSuccess) {
                [weakself clearSaveTransactionID:transaction.transactionIdentifier];
                [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
            }
        });
        ///循环静默验证，还未验证成功的凭据（正常不会存在）
    } else {
        ///无block需代理
        if ([QX9_GCIAPManager_MY7.delegate respondsToSelector:@selector(paySuccessToCheckFromService:checkServiceCallBack:)]) {
            [QX9_GCIAPManager_MY7.delegate paySuccessToCheckFromService:model checkServiceCallBack:^(BOOL isSuccess) {
                if (isSuccess) {
                    [weakself clearSaveTransactionID:transaction.transactionIdentifier];
                    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
                }
            }];
        }
    }
}

///请求商品
- (void)requestProducts:(NSArray *)productIDs completion:(GCIAPProductsResponseBlock)completion {
        
    self.requestProductsBlock = completion;
    self.request = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithArray:productIDs]];
    _request.delegate = self;
    [_request start];
}


#pragma mark - SKProductsRequestDelegate
- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response {
    self.request = nil;
#if DEBUG
    for(SKProduct * pro in response.products){
        
        NSLog(@"SKProduct 描述信息%@", [pro description]);
        NSLog(@"产品标题 %@" , pro.localizedTitle);
        NSLog(@"产品描述信息: %@" , pro.localizedDescription);
        NSLog(@"价格: %@" , pro.price);
        NSLog(@"Product id: %@" , pro.productIdentifier);
    }
#endif
    if(_requestProductsBlock) {
        _requestProductsBlock (request,response);
    }
}


#pragma mark - Store Observer
///canMakePayments
- (BOOL)isAuthorizedForPayments {
    return [SKPaymentQueue canMakePayments];
}

- (void)buy:(SKProduct *)product {
    
    SKMutablePayment *payment = [SKMutablePayment paymentWithProduct:product];
//    payment.quantity = (NSInteger)p.price;//购买次数=价钱
    if (payment.quantity == 0) {
        payment.quantity = 1;
    }
    //使用applicationUsername来存储订单号或者username等用法其实是一种错误的用法，这个参数其实是给苹果自己用的，用于识别出非法欺诈的内购，而不是给开发者使用,目前线上发现上iOS13和以下还是有数据，但是预计后续的所有iOS版本这个值将不再可用
//    payment.applicationUsername = self.orderId;
    [[SKPaymentQueue defaultQueue] addPayment:payment];
}


#pragma mark - SKPaymentTransactionObserver
- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray<SKPaymentTransaction *> *)transactions {
    for(SKPaymentTransaction *transaction in transactions) {
        switch (transaction.transactionState) {
            case SKPaymentTransactionStatePurchasing: break;
            // Do not block your UI. Allow the user to continue using your app.
            case SKPaymentTransactionStateDeferred:
                break;
            // The purchase was successful.
            case SKPaymentTransactionStatePurchased: [self handlePurchasedTransaction:transaction];
                break;
            // The transaction failed.
            case SKPaymentTransactionStateFailed: [self handleFailedTransaction:transaction];
                break;
            // There are restored products.
            case SKPaymentTransactionStateRestored: [self handleRestoredTransaction:transaction];
                break;
            default: break;
        }
    }
}

- (void)paymentQueue:(SKPaymentQueue *)queue removedTransactions:(NSArray<SKPaymentTransaction *> *)transactions {
//    for(SKPaymentTransaction *transaction in transactions) {
//        NSLog(@"【removedTransactions】 %@", transaction.payment.productIdentifier);
//    }
}

#pragma mark - 结束未完成的交易
-(void)removeAllUncompleteTransactionsBeforeNewPurchase {
    
    [self clearSaveData];
    NSArray* transactions = [SKPaymentQueue defaultQueue].transactions;
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithDictionary:MWCache.iapTransactionInfo];
    
    if (transactions.count >= 1) {

        for (NSInteger count = transactions.count; count > 0; count--) {
            
            SKPaymentTransaction* transaction = [transactions objectAtIndex:count-1];
            
            [dict removeObjectForKey:transaction.transactionIdentifier];

            if (transaction.transactionState == SKPaymentTransactionStatePurchased||transaction.transactionState == SKPaymentTransactionStateRestored) {
                
                [[SKPaymentQueue defaultQueue]finishTransaction:transaction];
            }
        }
    } else{
        
//         NSLog(@"没有历史未消耗订单");
    }
    
    MWCache.iapTransactionInfo = dict.mutableCopy;

}


#pragma mark - Handle Payment updatedTransactions

/// Handles successful purchase transactions.
-(void)handlePurchasedTransaction:(SKPaymentTransaction*)transaction {
    
    //从沙盒中获取交易凭证并且拼接成请求体数据
    NSURL *receiptUrl = [[NSBundle mainBundle] appStoreReceiptURL];
    NSData *receiptData = [NSData dataWithContentsOfURL:receiptUrl];
    
    if(!receiptData){
        !self.responseBlock?:self.responseBlock(NO,nil,GCIAPError(GCIAPErrorCodeCommon, @"购买失败"),nil);
        return;
    }
    
    NSString *receiptString = [receiptData base64EncodedStringWithOptions:NSDataBase64EncodingEndLineWithLineFeed];
//    NSLog(@"[handlePurchasedTransaction] - %@",receiptString);
    
    [self checkTransction:transaction receiptString:receiptString];
}

/// Handles failed purchase transactions.
-(void)handleFailedTransaction:(SKPaymentTransaction*)transaction {

//    NSLog(@"%@",[NSString stringWithFormat:@"[handleFailedTransaction] - productIdentifier = %@", transaction.payment.productIdentifier]);

    NSString *errMsg = nil;
    GCIAPErrorCode code = GCIAPErrorCodeFail;
    if(transaction.error.code != SKErrorPaymentCancelled) {
        errMsg = [NSString stringWithFormat:@"[Purchase Failed]code :%ld string:%@",transaction.error.code,transaction.error.localizedDescription];

    } else {
        errMsg = [NSString stringWithFormat:@"[Purchase Canceled]code :%ld string:%@",transaction.error.code,transaction.error.localizedDescription];
        code = GCIAPErrorCodeUserCancel;
    }

//    NSLog(@"err msg = %@",errMsg);
    
    // Finish the failed transaction.
    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
    if (self.responseBlock) {
        self.responseBlock(NO, nil, GCIAPError(code, errMsg),nil);
    }
}

/// Handles restored purchase transactions.
-(void)handleRestoredTransaction:(SKPaymentTransaction*)transaction {

//    NSLog(@"[handleRestoredTransaction]- %@.", transaction.payment.productIdentifier);

    // Finish the restored transaction.
    [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
    
    if (self.responseBlock) {
        self.responseBlock(NO, nil, GCIAPError(GCIAPErrorCodeCommon, @"购买过该商品"),nil);
    }

}


+ (BOOL)isJailDevice {
    if ([QX9_GCIAPManager_MY7 isJailBreakByFilePermission] || [QX9_GCIAPManager_MY7 isJailBreakByOpenUrl] || [QX9_GCIAPManager_MY7 isJailBreakByToolPath]) {
        return YES;
    }
    return NO;
}

+ (BOOL)isJailBreakByToolPath {
    NSArray *jailbreak_tool_paths = @[
                                      @"/Applications/Cydia.app",
                                      @"/Library/MobileSubstrate/MobileSubstrate.dylib",
                                      @"/bin/bash",
                                      @"/usr/sbin/sshd",
                                      @"/etc/apt",
                                      @"/private/var/lib/apt/",
                                      @"/Applications/limera1n.app",
                                      @"/Applications/greenpois0n.app",
                                      @"/Applications/blackra1n.app",
                                      @"/Applications/blacksn0w.app",
                                      @"/Applications/redsn0w.app",
                                      @"/Applications/Absinthe.app"
                                      ];

    for (int i=0; i<jailbreak_tool_paths.count; i++) {
        if ([[NSFileManager defaultManager] fileExistsAtPath:jailbreak_tool_paths[i]]) {
            NSLog(@"The device is jail broken!");
            return YES;
        }
    }
    NSLog(@"The device is NOT jail broken!");
    return NO;
}

+ (BOOL)isJailBreakByOpenUrl {
    if ([[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"cydia://"]]) {
        NSLog(@"The device is jail broken!");
        return YES;
    }
    NSLog(@"The device is NOT jail broken!");
    return NO;
}

+ (BOOL)isJailBreakByFilePermission {
    if ([[NSFileManager defaultManager] fileExistsAtPath:@"User/Applications/"]) {
        NSLog(@"The device is jail broken!");
        NSArray *appList = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:@"User/Applications/" error:nil];
        NSLog(@"appList = %@", appList);
        return YES;
    }
    //使用stat系列函数检测Cydia等工具

    struct stat stat_info;
    if (0 == stat("/Applications/Cydia.app", &stat_info)) {
        return  YES;
    }
    
    int ret;

    Dl_info dylib_info;

    int (*func_stat)(const char *, struct stat *) = stat;

    if ((ret = dladdr(func_stat, &dylib_info))) {

        NSString *str = [NSString stringWithFormat:@"%s",dylib_info.dli_fname];

        if (![str isEqualToString:@"/usr/lib/system/libsystem_kernel.dylib"]) {
            return YES;
        }
    }

    //通常情况下，会包含越狱机的输出结果会包含字符串： Library/MobileSubstrate/MobileSubstrate.dylib 。

    uint32_t count = _dyld_image_count();
    for (uint32_t i = 0 ; i < count; ++i) {

        NSString *name = [[NSString alloc]initWithUTF8String:_dyld_get_image_name(i)];
        if ([name containsString:@"Library/MobileSubstrate/MobileSubstrate.dylib"]) {
            return YES;
        }
    }

    //未越狱设备返回结果是null，越狱设备就各有各的精彩了，尤其是老一点的iOS版本越狱环境。

    char *env = getenv("DYLD_INSERT_LIBRARIES");
    if(env){
        return YES;
    }
    NSLog(@"The device is NOT jail broken!");
    return NO;
}


+ (BOOL)isSimuLator {
    if (TARGET_IPHONE_SIMULATOR == 1 && TARGET_OS_IPHONE == 1) {
        //模拟器
        return YES;
    } else {
        //真机
        return NO;
    }
}


@end


@implementation GCIAPManagerModel

@end
