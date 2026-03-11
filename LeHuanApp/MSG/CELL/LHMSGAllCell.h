//
//  LHMSGAllCell.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import <Foundation/Foundation.h>
//#import "YYLabel.h"
@class YYLabel;
@class YYAnimatedImageView;

@class MiMessagelh_cellH_eadView;

@interface LHMSGAllCell : NSObject

@end

@interface MiBaseNoneCell : UITableViewCell

@end

@class MiMessageNoneBaseTableViewCell;

@protocol BaseCellDelegate <NSObject>

- (void)longPress:(UILongPressGestureRecognizer *)longRecognizer;

- (void)press:(UILongPressGestureRecognizer *)longRecognizer;

- (void)pressOut:(UILongPressGestureRecognizer *)longRecognizer;

@optional

- (void)lhHeadClickFunc:(LHMessageFrameModel *)model;

- (void)lhReSendBtnFunc:(MiMessageNoneBaseTableViewCell *)baseCell;

@end

@interface MiMessageNoneBaseTableViewCell : MiBaseNoneCell

@property (nonatomic, weak) id<BaseCellDelegate> longPressDelegate;
// 消息model
@property(strong,nonatomic)LHMessageFrameModel *modelFrame;
// 头像
@property(strong,nonatomic)MiMessagelh_cellH_eadView *headImageView;
// 气泡
@property(strong,nonatomic)UIImageView *qiPaoView;
// 菊花
@property(strong,nonatomic)UIActivityIndicatorView *lhActivDicView;
// resend
@property(strong,nonatomic)UIButton *lhReSendBtn;
//时间
@property(strong,nonatomic)UILabel *lhTimeLabel;

@property(assign,nonatomic)BOOL report;

@property(strong,nonatomic)UIImageView *selectIcon;

@end

@interface MiMessagelh_cellH_eadView : UIView

@property(strong,nonatomic)UIImageView *imageView;
@property(assign,nonatomic)CGFloat borderGap;

@end

@interface MiMessagePicTableViewCell : MiMessageNoneBaseTableViewCell

@property(strong,nonatomic)UIImageView *pic;

@end

@interface MiMessageTxtTableViewCell : MiMessageNoneBaseTableViewCell

@property(strong,nonatomic)YYLabel *lhChattxtLabel;

@end

@interface MiMessageYuYinTableViewCell : MiMessageNoneBaseTableViewCell

@property(strong,nonatomic)YYLabel *lhChattxtLabel;

@property(strong,nonatomic)UIImageView *lhRedDotView;

-(void)playing;
-(void)stop;

@property(strong,nonatomic)YYAnimatedImageView *icon;
@property(strong,nonatomic)NSMutableArray *imgs;
@property(strong,nonatomic)NSMutableArray *fimgs;

@end



