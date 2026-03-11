//
//  GCEmojiView.m
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCEmojiView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCEmoji_MY7.h"

@interface GCEmojiCollectionViewCell : UICollectionViewCell

/** 表情文本 */
//@property (nonatomic, strong) UILabel            *emojiLb;

/** 表情图片 */
@property (nonatomic, strong) UIImageView        *emojiImgView;

@end


@interface QX9_GCEmojiView_MY7 () <UICollectionViewDelegate, UICollectionViewDataSource>

/** collectionView */
@property (nonatomic, strong) UICollectionView    *collectionView;

/** 发送按钮 */
@property (nonatomic, strong) UIButton            *sendBtn;

/** 删除按钮 */
@property (nonatomic, strong) UIButton            *deleteBtn;

/** 数据源 */
@property (nonatomic, strong) NSArray <QX9_GCEmoji_MY7 *> *data;

@end

@implementation QX9_GCEmojiView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        // 分割线
        UIView *lineView = [UIView new];
        lineView.frame = CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, 0.5);
        lineView.backgroundColor = GCColor_Line;
        [self addSubview:lineView];
        
        // collection
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        CGFloat size = (int)((UIScreen.mainScreen.bounds.size.width - 20) / 7.f);
        layout.minimumLineSpacing = 10;
        layout.minimumInteritemSpacing = 0;
        layout.itemSize = CGSizeMake(size, 35);
        layout.sectionInset = UIEdgeInsetsMake(15, 10, layout.itemSize.height + fmax(SafeArea_H, 15) + 5, 10);

        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0.5, UIScreen.mainScreen.bounds.size.width, self.frame.size.height - 0.5) collectionViewLayout:layout];
        [_collectionView registerClass:GCEmojiCollectionViewCell.class forCellWithReuseIdentifier:@"GCEmojiCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        [self addSubview:_collectionView];
        
        // 发送按钮
        _sendBtn = [[UIButton alloc] initWithFrame:(CGRectMake(self.frame.size.width - 65, self.frame.size.height - 35 - fmax(SafeArea_H, 15), 50, 35))];
        [_sendBtn addTarget:self action:@selector(sendBtnAction) forControlEvents:UIControlEventTouchUpInside];
        [_sendBtn setTitle:@"发送" forState:UIControlStateNormal];
        [_sendBtn setTitleColor:[UIColor colorWithRed:(203)/255.0 green:(203)/255.0 blue:(203)/255.0 alpha:1] forState:UIControlStateNormal];
        [_sendBtn setTitleColor:UIColor.whiteColor forState:UIControlStateSelected];
        _sendBtn.layer.masksToBounds = YES;
        _sendBtn.layer.cornerRadius = 5;
        _sendBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
        _sendBtn.backgroundColor = [UIColor whiteColor];
        [self addSubview:_sendBtn];
        
        // 删除按钮
        _deleteBtn = [[UIButton alloc] initWithFrame:(CGRectMake(_sendBtn.frame.origin.x - _sendBtn.frame.size.width - 15, _sendBtn.frame.origin.y, _sendBtn.frame.size.width, _sendBtn.frame.size.height))];
        [_deleteBtn addTarget:self action:@selector(deleteBtnAction) forControlEvents:UIControlEventTouchUpInside];
        [_deleteBtn setImage:[GCModuleService imageNamed:@"emoji_delete"] forState:UIControlStateNormal];
//        [_deleteBtn setImage:[UIImage imageNamed:@"im_chat_chatBar_emoji_delete_select"] forState:UIControlStateSelected];
        [self addSubview:_deleteBtn];
        
        // 布局
        [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.bottom.offset(0);
            make.top.offset(0.5);
        }];
        
        [_sendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.offset(-15);
            make.width.offset(50);
            make.height.offset(35);
            make.bottom.offset(- fmax(SafeArea_H, 15));
        }];
        
        [_deleteBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.equalTo(self.sendBtn.mas_left).offset(-15);
            make.width.height.centerY.equalTo(self.sendBtn);
        }];
    }
    return self;
}


- (NSArray *)data {
    if (!_data) {
        _data = QX9_GCEmoji_MY7.allEmojis;
    }
    return _data;
}


- (void)setBgColor:(UIColor *)bgColor {
    _bgColor = bgColor;
    self.collectionView.backgroundColor = bgColor;
}

#pragma mark -- UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.data.count;
}


- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCEmojiCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCEmojiCollectionViewCell" forIndexPath:indexPath];
    cell.emojiImgView.image = self.data[indexPath.item].image;
    return cell;
}


- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.delegate respondsToSelector:@selector(emojiView:didSelectEmojiString:)]) {
        [self.delegate emojiView:self didSelectEmojiString:self.data[indexPath.item].code];
    }
}


#pragma mark - 发送
- (void)sendBtnAction {
    if ([self.delegate respondsToSelector:@selector(sendActionWithEmojiView:)]) {
        [self.delegate sendActionWithEmojiView:self];
    }
}


#pragma mark - 删除
- (void)deleteBtnAction {
    if ([self.delegate respondsToSelector:@selector(deleteActionWithEmojiView:)]) {
        [self.delegate deleteActionWithEmojiView:self];
    }
}


#pragma mark - 更新按钮状态
- (void)update:(NSString *)text {
    if (text.length) {
        self.deleteBtn.selected = YES;
        self.sendBtn.selected = YES;
        self.sendBtn.backgroundColor = GCColor_Main;
    } else {
        self.deleteBtn.selected = NO;
        self.sendBtn.selected = NO;
        self.sendBtn.backgroundColor = UIColor.whiteColor;
    }
}

/// 设置发送按钮标题
- (void)sendBtnTitle:(NSString *)text {
    [self.sendBtn setTitle:text forState:UIControlStateNormal];
}

@end



@implementation GCEmojiCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        _emojiImgView = UIImageView.new;
        _emojiImgView.frame = CGRectMake(0, 0, 28, 28);
        _emojiImgView.center = CGPointMake(frame.size.width/2, frame.size.height/2);
        [self.contentView addSubview:_emojiImgView];

//        _emojiLb = [UILabel new];
//        _emojiLb.frame = self.bounds;
//        _emojiLb.font = [UIFont systemFontOfSize:27];
//        _emojiLb.textAlignment = NSTextAlignmentCenter;
//        [self.contentView addSubview:_emojiLb];
    }
    return self;
}

@end
