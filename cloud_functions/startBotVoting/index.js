const functions = require('firebase-functions');
const admin = require('firebase-admin');
// To avoid deployment errors, do not call admin.initializeApp() in your code

exports.startBotVoting = functions.runWith({
  memory: '256MB',
  timeoutSeconds: 540 // 9 минут максимум для Cloud Functions
}).https.onCall(async (data, context) => {
  try {
    // 1. Получаем ID вопроса из параметров
    const questionId = data.questionId;
    if (!questionId) {
      throw new functions.https.HttpsError('invalid-argument', 'Не указан questionId');
    }

    console.log(`Начинаем голосование ботов для вопроса: ${questionId}`);

    // 2. Предварительные проверки
    const db = admin.firestore();
    const questionRef = db.collection('Question').doc(questionId);
    const questionDoc = await questionRef.get();

    if (!questionDoc.exists) {
      throw new functions.https.HttpsError('not-found', 'Вопрос не найден');
    }

    const questionData = questionDoc.data();
    const timer = questionData.Timer || 0;
    const isThisOrThat = questionData.ThisorThat || false;

    console.log(`Тип вопроса: ${isThisOrThat ? 'This/That' : 'Yes/No'}, Таймер: ${timer} минут`);

    // 3. Определяем диапазон голосов в зависимости от Timer (в минутах)
    let minVotes, maxVotes;
    switch (timer) {
      case 2:
        minVotes = 1;
        maxVotes = 5;
        break;
      case 10:
        minVotes = 5;
        maxVotes = 15;
        break;
      case 720: // 12 часов
        minVotes = 15;
        maxVotes = 100;
        break;
      case 1440: // 24 часа
        minVotes = 100;
        maxVotes = 250;
        break;
      default:
        minVotes = 1;
        maxVotes = 5;
    }

    // 4. Загружаем список ботов (isBot: true)
    const botsSnapshot = await db.collection('Users').where('isBot', '==', true).get();
    let botUids = botsSnapshot.docs.map(doc => doc.id);
    
    console.log(`Найдено ботов: ${botUids.length}`);

    if (botUids.length === 0) {
      return { status: 'error', message: 'Не найдено доступных ботов', votesCount: 0 };
    }

    // Перемешиваем список ботов в случайном порядке
    botUids = botUids.sort(() => Math.random() - 0.5);

    // 5. Исключаем ботов, которые уже голосовали
    const votedBotsSnapshot = await db.collection('UserReactionsQuestion')
      .where('refQuestion', '==', questionRef)
      .get();
    
    const votedUserRefs = votedBotsSnapshot.docs.map(doc => doc.data().UserReactions);
    const votedBotUids = [];
    
    for (const userRef of votedUserRefs) {
      if (userRef && userRef.id) {
        votedBotUids.push(userRef.id);
      }
    }
    
    console.log(`Из них уже голосовали: ${votedBotUids.length}`);
    const availableBotUids = botUids.filter(uid => !votedBotUids.includes(uid));
    console.log(`Доступно для голосования: ${availableBotUids.length} ботов`);

    // 6. Определяем количество голосов для текущей сессии
    const requestedVoteCount = Math.floor(Math.random() * (maxVotes - minVotes + 1)) + minVotes;
    const voteCount = Math.min(requestedVoteCount, availableBotUids.length);
    
    console.log(`Запланировано голосов: ${voteCount} (запрошено: ${requestedVoteCount})`);

    if (voteCount === 0) {
      return { status: 'warning', message: 'Все боты уже проголосовали', votesCount: 0 };
    }

    // 7. Рассчитываем интервал голосования (равномерный в рамках времени жизни CF)
    const maxFunctionTimeMs = 520 * 1000; // 520 сек (запас до 9 минут таймаута CF)
    const actualTimeMs = Math.min(timer * 60 * 1000, maxFunctionTimeMs);
    const intervalMs = Math.max(actualTimeMs / voteCount, 500); // Минимум 500мс между голосами
    
    console.log(`Интервал между голосами: ${intervalMs}мс`);

    // 8. ЗАПУСК ЦИКЛА ГОЛОСОВАНИЯ
    let votesCast = 0;
    const startTime = Date.now();
    
    for (let i = 0; i < voteCount; i++) {
      if (Date.now() - startTime > maxFunctionTimeMs) {
        console.log(`Достигнут хард-лимит времени выполнения функции после ${votesCast} голосов`);
        break;
      }
      
      const botUid = availableBotUids[i];
      const botRef = db.collection('Users').doc(botUid);

      if (i > 0) {
        await new Promise(resolve => setTimeout(resolve, intervalMs));
      }

      const updatedQuestionDoc = await questionRef.get();
      if (!updatedQuestionDoc.exists) {
        console.log(`Вопрос был удален или скрыт. Прерываем после ${votesCast} голосов`);
        break;
      }

      // Генерируем решение This/That либо Yes/No
      const answer = isThisOrThat
        ? (Math.random() > 0.5 ? 'This' : 'That')
        : (Math.random() > 0.5 ? 'Yes' : 'No');

      const botDoc = await botRef.get();
      const isPremium = botDoc.exists && (botDoc.data().Premium || false);

      try {
        // 9. Записываем голос через транзакцию (избегаем race conditions)
        await db.runTransaction(async (transaction) => {
          const latestQuestionDoc = await transaction.get(questionRef);
          if (!latestQuestionDoc.exists) throw new Error('Вопрос удален во время транзакции');

          const latestQuestionData = latestQuestionDoc.data();
          
          if (isThisOrThat) {
            if (answer === 'This') {
              transaction.update(questionRef, { Yes_This: (latestQuestionData.Yes_This || 0) + 1 });
            } else {
              transaction.update(questionRef, { No_That: (latestQuestionData.No_That || 0) + 1 });
            }
          } else {
            if (answer === 'Yes') {
              transaction.update(questionRef, { Yes_This: (latestQuestionData.Yes_This || 0) + 1 });
            } else {
              transaction.update(questionRef, { No_That: (latestQuestionData.No_That || 0) + 1 });
            }
          }

          transaction.update(questionRef, {
            UsersReactions: admin.firestore.FieldValue.arrayUnion(botRef)
          });

          if (isPremium) {
            transaction.update(questionRef, {
              TheFirstPremium: admin.firestore.FieldValue.arrayUnion({ RefUserDT: botRef })
            });
          }

          const reactionDocRef = db.collection('UserReactionsQuestion').doc();
          transaction.set(reactionDocRef, {
            UserReactions: botRef,
            refQuestion: questionRef,
            AnswerQuestions: answer,
            DateTimeCreation: admin.firestore.FieldValue.serverTimestamp(),
            TheCreatorOfTheQuestionIsAUser: latestQuestionData.CreatorUser || null,
            PremiumUser: isPremium
          });
        });

        votesCast++;
        console.log(`Бот [${botUid}] проголосовал: ${answer}`);
      } catch (transactionError) {
        console.error(`Ошибка транзакции для бота ${botUid}:`, transactionError);
      }
    }

    // 10. Завершение работы
    const elapsedTime = (Date.now() - startTime) / 1000;
    console.log(`Сессия завершена: ${votesCast} голосов за ${elapsedTime} секунд`);
    
    return {
      status: 'success',
      votesCount: votesCast,
      requestedVotes: requestedVoteCount,
      elapsedTime: elapsedTime,
      message: `Успешно симулировано ${votesCast} голосов алгоритмом.`
    };
  } catch (error) {
    console.error('Критическая ошибка (startBotVoting):', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});
