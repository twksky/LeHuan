//
//  GCMomentInteracViewModel.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/19.
//

#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, GCMomentInteractType) {
    GCMomentInteractTypePraise,   //点赞
    GCMomentInteractTypeComment,  //评论
    GCMomentInteractTypeForward,  //转发
    GCMomentInteractTypePreviewPraise, //预览图片/视频点赞
    GCMomentInteractTypePreviewForward,//预览图片/视频转发
};

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCMomentInteracViewModel : NSObject
//类型
@property (nonatomic, assign) GCMomentInteractType type;
//数量
@property (nonatomic, copy) NSString *countStr;
//是否需要高亮（当前只有点赞存在这个场景）
@property (nonatomic, assign) BOOL isHighlight;
//正常状态文字颜色
@property (nonatomic, copy) NSString *normalTextColor;
//高亮状态文字颜色
@property (nonatomic, copy) NSString *highlightTextColor;


//图片名
@property (nonatomic, copy, readonly) NSString *imageName;
//点击回调
@property (nonatomic, copy) void(^clickHandler)(void);

@end

NS_ASSUME_NONNULL_END
