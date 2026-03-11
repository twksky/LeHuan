//
//  GCIntroduceEditImageCollectionViewCell.m
//  GCMine
//
//  Created by pst on 2022/2/9.
//

#import "QX9_GCIntroduceEditImageCollectionViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCIntroduceEditImageCollectionViewCell_MY7 ()

/** addBtn */
@property (nonatomic, strong) UIButton *addBtn;
/** 删除 */
@property (nonatomic, strong) UIButton *clearBtn;
@end

@implementation QX9_GCIntroduceEditImageCollectionViewCell_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- data
-(void)setImageUrl:(NSString *)imageUrl{
    _imageUrl = imageUrl;
    if (imageUrl.length) {
        self.addBtn.hidden = YES;
        self.picImg.hidden = NO;
        
        [self.picImg sd_setImageWithURL:[NSURL URLWithString:imageUrl] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            
        }];
    }
    else{
        self.addBtn.hidden = NO;
        self.picImg.hidden = YES;
    }
}

#pragma mark -- UI

-(void)configSubviews{
    [self picImg];
    [self addBtn];
    [self clearBtn];
}

/** picImg */
-(UIImageView *)picImg{
    if (!_picImg) {
        _picImg = [UIImageView new];
        _picImg.contentMode = UIViewContentModeScaleAspectFill;
        _picImg.backgroundColor = [UIColor lightGrayColor];
        GCViewRadius(_picImg, 6);
        [self.contentView addSubview:_picImg];
        [_picImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return _picImg;
}
/** addBtn */
-(UIButton *)addBtn{
    if (!_addBtn) {
        _addBtn = [UIButton new];
        GCViewRadius(_addBtn, 6);
        _addBtn.backgroundColor = GCColorFromString(@"EEEEEF");
        [_addBtn setImage:[GCMineModuleService imageNamed:@"mine_introduce_add"] forState:0];
        _addBtn.userInteractionEnabled = NO;
        [self.contentView addSubview:_addBtn];
        [_addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return _addBtn;
}
/** addBtn */
-(UIButton *)clearBtn{
    if (!_clearBtn) {
        _clearBtn = [UIButton new];
        [_clearBtn setImage:[GCModuleService imageNamed:@"moment_icon_photo_delete"] forState:0];
        [_clearBtn addTarget:self action:@selector(clearClicked:) forControlEvents:UIControlEventTouchUpInside];
        _picImg.userInteractionEnabled = YES;
        [self.picImg addSubview:_clearBtn];
        [_clearBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(15);
            make.right.top.equalTo(self.picImg);
        }];
    }
    return _clearBtn;
}
#pragma mark -- action

// 删除图片
-(void)clearClicked:(UIButton *)button{
    if ([self.delegate respondsToSelector:@selector(didClearImageWithImageUrl:)]) {
        [self.delegate didClearImageWithImageUrl:self.imageUrl];
    }
}
@end
