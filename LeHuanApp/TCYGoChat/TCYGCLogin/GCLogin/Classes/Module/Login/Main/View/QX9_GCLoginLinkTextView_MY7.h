//
//  GCLoginLinkTextView.h
//  GCLogin
//
//  Created by pst on 2022/1/15.
//

//  带链接的文本view（常用于登录的用户协议和隐私政策）
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN

@class GCLoginLinkTextModel;
@interface QX9_GCLoginLinkTextView_MY7 : UITextView


/**
 *  设置链接文本
 *  @param fullText ：全文本内容
 *  @param fullTextAttributes ：文本设置
 *  @param linkTextModels ：链接model
 *  @param linkTextAttributes ：链接文本设置
 */
- (void)setFullText:(NSString *)fullText
 fullTextAttributes:(nullable NSDictionary *)fullTextAttributes
     linkTextModels:(NSArray<GCLoginLinkTextModel *> *)linkTextModels
 linkTextAttributes:(NSDictionary *)linkTextAttributes;

@end

@interface TCYGCLoginLinkTextModel : NSObject

@property (nonatomic, copy, readonly) NSString *linkText;// 字体
@property (nonatomic, copy, readonly) NSString *linkUrl;// 链接标识
@property (nonatomic, copy, readonly) void(^linkBlock)(NSString *linkText, NSString *linkUrl);// 点击回调

/*
 *  初始化
 *
 *  @param linkText     要链接的文本
 *  @param linkUrl      链接文本对应的链接地址（不能为nil且不能是中文，且含有多个链接模型的时候，对于不同的文本，它们的链接地址不能一样，否则会在点击的时候找不到真正匹配的文本和事件）
 *  @param linkBlock    链接文本对应要执行的事件
 *
 *  @return 链接模型
 */
- (instancetype)initWithLinkText:(NSString *)linkText
                         linkUrl:(NSString *)linkUrl
                       linkBlock:(void(^)(NSString *bLinkText, NSString *bLinkUrl))linkBlock;
@end

NS_ASSUME_NONNULL_END
