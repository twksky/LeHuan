//
//  GCPushView.m
//  GCPublic
//
//  Created by alfie on 2022/3/8.
//

#import "GCPushView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "GCMessage.h"

@interface GCPushView ()

/** 头像 */
@property (nonatomic, strong) UIImageView       *avatarImgView;

/** 昵称 */
@property (nonatomic, strong) UILabel           *nicknameLb;

/** 内容 */
@property (nonatomic, strong) UILabel           *contentLb;

/** 分割线 */
@property (nonatomic, strong) UIView            *lineView;

/** 按钮 */
@property (nonatomic, strong) UIButton           *operationBtn;

/** 数据 */
@property (nonatomic, strong) id                 data;

/** 类型 */
@property (nonatomic, assign) GCPushType         pushType;

@end


@implementation GCPushView

#pragma mark - 构造
- (instancetype)init {
    if (self = [super init]) {
        
        [self roundCornerRadius:10 borderWidth:0 borderColor:nil];
        self.backgroundColor = UIColor.whiteColor;
        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)]];
        
        // 头像
        _avatarImgView = UIImageView.new;
        _avatarImgView.contentMode = UIViewContentModeScaleAspectFill;
        [_avatarImgView roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self addSubview:_avatarImgView];
        
        // 昵称
        _nicknameLb = [[UILabel.new makeFont:GCFont_Regular(14)] makeTextColor:GCColor_Text1];
        [self addSubview:_nicknameLb];

        // 内容
        _contentLb = [UILabel.new makeFont:GCFont_Regular(12)];
        [self addSubview:_contentLb];
        
        // 分割线
        _lineView = [UIView.new makeBackgroundColor:GCColor_Line];
        [self addSubview:_lineView];

        // 按钮
        _operationBtn = [[[UIButton.new makeTitle:@"回复"] makeTitleFont:GCFont_Regular(14)] makeTitleColor:GCColor_Text2];
        _operationBtn.userInteractionEnabled = NO;
        [self addSubview:_operationBtn];

        // 布局
        [_avatarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(10);
            make.top.offset(9);
            make.height.width.offset(50);
        }];
        
        [_nicknameLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.avatarImgView.mas_right).offset(8);
            make.top.offset(12);
            make.right.equalTo(self.lineView.mas_left).offset(-5);
        }];
        
        [_contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.equalTo(self.nicknameLb);
            make.bottom.offset(-12);
        }];
        
        [_lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.width.offset(1);
            make.right.offset(-60);
            make.top.offset(17);
            make.bottom.offset(-17);
        }];
        
        [_operationBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.width.offset(60);
            make.height.offset(50);
            make.right.centerY.offset(0);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachMsg:(GCMessage *)msg displayContent:(id)content {
    self.data = msg;
    self.pushType = GCPushTypeChatMsg;
    GCUserModel *user = msg.sender;
    [_avatarImgView sd_setImageWithURL:[NSURL URLWithString:NoneNullString([user.avatar gc_imageUrlWithQuality:20])] placeholderImage:PlaceholderImage_UserAvatar];
    _nicknameLb.text = user.nickname;
    if ([content isKindOfClass:NSString.class]) {
        _contentLb.text = content;
    } else {
        _contentLb.attributedText = content;
    }
}


#pragma mark - 点击
- (void)tapAction {
    
    if ([self.delegate respondsToSelector:@selector(pushView:tapActionWithType:data:)]) {
        [self.delegate pushView:self tapActionWithType:self.pushType data:self.data];
    }

}

@end
