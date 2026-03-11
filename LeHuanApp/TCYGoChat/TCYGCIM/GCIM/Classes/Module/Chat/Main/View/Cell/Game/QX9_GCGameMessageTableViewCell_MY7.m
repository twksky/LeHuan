//
//  GCGameMessageTableViewCell.m
//  GCIM
//
//  Created by 桓征 on 2022/3/29.
//

#import "QX9_GCGameMessageTableViewCell_MY7.h"
#import "MOAnimationView.h"
#import "TCYGCDatabase.h"

@interface QX9_GCGameMessageTableViewCell_MY7 ()
//动画
@property (nonatomic, strong) MOAnimationView *animationView;
//显示内容图片
@property (nonatomic, strong) UIImageView *imgView;
@end

@implementation QX9_GCGameMessageTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.boxView addSubview:self.imgView];
        [self.boxView addSubview:self.animationView];
        [self.imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.boxView);
        }];
        [self.animationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.boxView);
        }];
    }
    return self;
}

- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    NSString *jsonFileName = @"";
    if (data.msgType == GCMessageType_Dice) {
        GCDiceMessageContent *content = data.content;
        NSArray *imgNameArray = @[@"im_chat_game_dice_1",@"im_chat_game_dice_2",@"im_chat_game_dice_3",@"im_chat_game_dice_4",@"im_chat_game_dice_5",@"im_chat_game_dice_6"];
        if (content.value > 6) {
            return;
        }
        NSString *imgName = imgNameArray[content.value-1];
        self.imgView.image = [GCIMModuleService imageNamed:imgName];
        jsonFileName = @"im_chat_dice";
    } else if (data.msgType == GCMessageType_FingerGuessing) {
        GCFingerGuesssingMessageContent *content = data.content;
        NSArray *imgNameArray = @[@"im_chat_game_rock",@"im_chat_game_scissors",@"im_chat_game_paper"];
        if (content.value > 3) {
            return;
        }
        NSString *imgName = imgNameArray[content.value-1];
        self.imgView.image = [GCIMModuleService imageNamed:imgName];
        jsonFileName = @"im_chat_guess_gesture";
    }
    [self setAnimationWithName:jsonFileName];
    if (!data.isBrowsed) {
        [self.animationView stop];
        self.imgView.hidden = YES;
        self.animationView.hidden = NO;
        __block int64_t msgId = data.msgId;
        [self.animationView playWithPlayTimes:1 completeBlock:^(BOOL complete) {
            if (self.data.msgId != msgId) {
                return;
            }
            self.animationView.hidden = YES;
            self.imgView.hidden = NO;
        }];
        data.isBrowsed = YES;
        [GCDatabase updateMessage:data property:@"isBrowsed"];
    } else {
        [self.animationView stop];
        self.animationView.hidden = YES;
        self.imgView.hidden = NO;
    }
}

/// 设置json动画
- (void)setAnimationWithName:(NSString *)name {
    NSBundle *bundle = [NSBundle bundleForClass:[self class]];
    NSURL *url = [bundle URLForResource:@"GCIM" withExtension:@"bundle"];
    bundle = [NSBundle bundleWithURL:url];
    [self.animationView makeAnimationWithName:name subdirectory:@"Json" bundle:bundle];
}

#pragma mark - Getter

- (MOAnimationView *)animationView {
    if (!_animationView) {
        _animationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        _animationView.hidden = YES;
    }
    return _animationView;
}

- (UIImageView *)imgView {
    if (!_imgView) {
        _imgView = [[UIImageView alloc] init];
        _imgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _imgView;
}
@end
