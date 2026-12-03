<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<title>手話単語フラッシュ学習 - ShuwaApp</title>
<!-- 日本語フォント（Google Fonts）を読み込み -->
<link rel="preconnect" href="https://googleapis.com">
<link rel="preconnect" href="https://gstatic.com" crossorigin>
<link href="https://googleapis.com/css2?family=Zen+Maru+Gothic:wght@500;700&display=swap" rel="stylesheet">

<style>
/* 全体の色指定 */
:root {
    --bg-color: #FFF8F0;
    --card-bg: #FFFFFF;
    --main-orange: #FFA260;
    --main-orange-hover: #FF8E42;
    --soft-orange: #FFD2B3;
    --text-color: #524339;
    --screen-bg: #2D2622;
}

body {
    background-color: var(--bg-color);
    color: var(--text-color);
    font-family: 'Zen Maru Gothic', sans-serif;
    margin: 0;
    padding: 40px 20px;
    display: flex;
    justify-content: center;
    align-items: center;
    min-height: 100vh;
    box-sizing: border-box;
}

/* アプリ全体を包む白いカード枠 */
.app-container {
    background-color: var(--card-bg);
    width: 100%;
    max-width: 600px;
    padding: 36px 32px;
    border-radius: 32px;
    box-shadow: 0 12px 30px rgba(255, 162, 96, 0.15);
    text-align: center;
}

h1 {
    font-size: 26px;
    margin: 0 auto 14px auto;
    color: var(--text-color);
    letter-spacing: 0.05em;
    display: inline-block;
    position: relative;
    padding-bottom: 10px;
    border-bottom: 4px dotted #FFB380;
    }

.subtitle {
    font-size: 14px;
    color: #8C7A6B;
    margin: 0 0 24px 0;
}

/* 単語・動画を表示するメインモニター */
#screen {
    background-color: var(--screen-bg);
    width: 500px;
    height: 300px;
    margin: 0 auto 28px auto;
    border-radius: 20px;
    overflow: hidden;
    display: flex;
    justify-content: center;
    align-items: center;
    box-shadow: inset 0 0 0 4px #FFE8D6;
    position: relative;
}

/* 単語テキスト */
#word-text {
    color: #FFFDF9;
    font-size: 46px;
    font-weight: 700;
    margin: 0;
    padding: 0 20px;
    letter-spacing: 0.08em;
}

#word-text.is-waiting {
    font-size: 24px;
    color: #FFD2B3;
    letter-spacing: 0.1em;
}

/* 待機中のスタートボタン */
#toggle-btn {
    background-color: var(--main-orange);
    color: white;
    border: 2px solid var(--main-orange);
    width: 220px;
    height: 54px;
    font-size: 21px;
    font-weight: 700;
    font-family: inherit;
    border-radius: 50px;
    cursor: pointer;
    box-shadow: 0 5px 0 #E6823C;
    transition: all 0.15s ease;
}

#toggle-btn:hover {
    background-color: var(--main-orange-hover);
    border-color: var(--main-orange-hover);
    transform: translateY(2px);
    box-shadow: 0 3px 0 #E6823C;
}

/* 再生中のストップボタン */
#toggle-btn.is-running {
    background-color: #FFF5EB;
    color: var(--main-orange-hover);
    border: 2px solid var(--soft-orange);
    box-shadow: 0 4px 0 var(--soft-orange);
}

#toggle-btn.is-running:hover {
    background-color: #FFECD9;
    transform: translateY(2px);
    box-shadow: 0 2px 0 var(--soft-orange);
}

footer {
    margin-top: 24px;
    font-size: 12px;
    color: #A69588;
}
</style>
</head>
<body>

<div class="app-container">
    <h1>手話単語フラッシュ学習</h1>
    <p class="subtitle">単語を見て、手話の動きをイメージしよう！</p>

    <div id="screen">
        <div id="word-box"><p id="word-text" class="is-waiting">スタートを押してね</p></div>
        <div id="video-box"></div>
    </div>

    <button id="toggle-btn">▶ スタート</button>

    <footer>
        ShuwaApp - 手話学習サポート
    </footer>
</div>

<script>
'use strict'

const words = [
    <c:forEach var="w" items="${wordList}" varStatus="status">
        {
            id: ${w.id},
            word: "${w.word}",
            url: "${w.url}",
            startSecond: ${w.startSecond},
            endSecond: ${w.endSecond}
        }<c:if test="${!status.last}">,</c:if>
    </c:forEach>
];

// 画面のパーツ取得
const toggleBtn = document.getElementById('toggle-btn');
const wordBox = document.getElementById('word-box');
const wordText = document.getElementById('word-text');
const videoBox = document.getElementById('video-box');

let isRunning = false;
let timerId = null;

function showNextWord() {
    if (isRunning === false) {
        return;
    }

    videoBox.style.display = 'none';
    videoBox.innerHTML = '';

    const randomIndex = Math.floor(Math.random() * words.length);
    const currentWord = words[randomIndex];

    wordText.classList.remove('is-waiting');
    wordText.textContent = currentWord.word;

    
    wordText.textContent = currentWord.word;
    wordBox.style.display = 'block';

    timerId = setTimeout(function() {
        wordBox.style.display = 'none';

        const videoId = currentWord.url.split('youtu.be/')[1].split('?')[0];

        const embedUrl = 'https://youtube.com/embed/' + videoId
            + '?autoplay=1&mute=1&controls=0&start=' + currentWord.startSecond
            + '&end=' + currentWord.endSecond;
        
        videoBox.innerHTML = '<iframe width="500" height="300" src="' + embedUrl + '" frameborder="0" allow="autoplay; encrypted-media" allowfullscreen></iframe>';
        videoBox.style.display = 'block';

        timerId = setTimeout(function() {
            showNextWord();
        }, (currentWord.endSecond - currentWord.startSecond) * 1000);
        
    }, 2000);
}

toggleBtn.onclick = function() {
    if (isRunning === false) {
        isRunning = true;
        toggleBtn.textContent = '■ ストップ';
        toggleBtn.classList.add('is-running');
        showNextWord();
    } else {
        isRunning = false;
        toggleBtn.textContent = '▶ スタート';
        toggleBtn.classList.remove('is-running');
        clearTimeout(timerId);
        wordText.classList.add('is-waiting'); // 待機メッセージ用のスタイルに戻す
        wordText.textContent = 'スタートを押してね';
        wordBox.style.display = 'block';
        videoBox.style.display = 'none';
        videoBox.innerHTML = '';
    }
};
</script>
</body>
</html>
