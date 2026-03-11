//
//  GCHotChatRootView.m
//  GCIM
//
//  Created by Yufei on 2022/2/9.
//

#import "QX9_GCHotChatRootView_MY7.h"
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>

@interface QX9_GCHotChatRootView_MY7 ()

/// 头像
@property (nonatomic, strong) UIImageView * headerV;

/// 房间名
@property (nonatomic, strong) UILabel * nameLab;

/// 人数
@property (nonatomic, strong) UIButton * numBtn;

/// 去聊天按钮
@property (nonatomic, strong) UIButton * goChatBtn;
  

@end

@implementation QX9_GCHotChatRootView_MY7

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    //view add
    
}


/// 在线人数
/// @param value 人数
- (void)setNumBtnValue:(int64_t)value {
    if (value > 999) {
        //爆满
        [_numBtn setImage:[GCIMModuleService imageNamed:@"im_room_person_red"] forState:UIControlStateNormal];
        _numBtn.titleLabel.font = GCFont_Regular(10);
        _numBtn.titleLabel.textColor = GCColor_Red;
        [_numBtn setTitle:@"爆满" forState:UIControlStateNormal];
    } else {
        [_numBtn setImage:[GCIMModuleService imageNamed:@"im_room_person"] forState:UIControlStateNormal];
        _numBtn.titleLabel.font = GCFont_Regular(10);
        _numBtn.titleLabel.textColor = GCColor_Text4;
        [_numBtn setTitle: [NSString stringWithFormat:@"%lld",value] forState:UIControlStateNormal];
    }
    [_numBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:0];
  
}

#pragma mark- Event

#pragma mark- Getting
- (UIImageView *)headerV {
    if (!_headerV) {
        _headerV = [[UIImageView alloc] init];
    }
    return _headerV;
}
        
 
- (UILabel *)nameLab {
    if (!_nameLab) {
        _nameLab = [[UILabel alloc] init];
        _nameLab.textColor = GCColor_Text1;
        _nameLab.font = GCFont_Semibold(13);
    }
    return _nameLab;
}
        
 
- (UIButton *)numBtn {
    if (!_numBtn) {
        _numBtn = [UIButton new];
       
    }
    return _numBtn;
}


        
 
- (UIButton *)goChatBtn {
    if (!_goChatBtn) {
        _goChatBtn = [UIButton new];
//        _goChatBtn.backgroundColor = GCColorFromString(@"<#colorStr#>");
//        [_goChatBtn addTarget:self action:@selector(<#method#>)  forControlEvents:UIControlEventTouchUpInside];
//        [_goChatBtn setImage:[GCMineModuleService imageNamed:@"<#imgName#>"] forState:UIControlStateNormal];
//        _goChatBtn.titleLabel.font = GCFont_Regular(<#fontSize#>)
    }
    return _goChatBtn;
}
      



@end
