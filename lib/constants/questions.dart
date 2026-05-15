class AssessmentQuestions {
  static List<Map<String, dynamic>> questions(String lang) {
    if (lang == 'hi') {
      return [
        {
          'id': 1,
          'question': 'आपकी शरीर बनावट (Body Type) कैसी है?',
          'options': [
            {'text': 'पतली / दुबली', 'desc': 'हड्डियाँ उभरी हुई, वजन कम, शरीर शुष्क', 'type': 'Vata'},
            {'text': 'मध्यम', 'desc': 'शरीर संतुलित, न ज्यादा पतला न ज्यादा भारी', 'type': 'Pitta'},
            {'text': 'भारी / स्थूल', 'desc': 'शरीर भारी, वजन अधिक, आसानी से पसीना आता है', 'type': 'Kapha'}
          ]
        },
        {
          'id': 2,
          'question': 'आपकी पाचन शक्ति (Digestion) कैसी है?',
          'options': [
            {'text': 'अनियमित', 'desc': 'कभी भूख लगती है, कभी नहीं, गैस बनती है', 'type': 'Vata'},
            {'text': 'तेज', 'desc': 'समय पर तेज भूख लगती है, एसिडिटी की समस्या', 'type': 'Pitta'},
            {'text': 'धीमी', 'desc': 'कम भूख लगती है, भारीपन महसूस होता है', 'type': 'Kapha'}
          ]
        },
        {
          'id': 3,
          'question': 'आपकी नींद (Sleep Quality) कैसी है?',
          'options': [
            {'text': 'कच्ची नींद', 'desc': 'देर से नींद आना, जल्दी खुल जाना', 'type': 'Vata'},
            {'text': 'गहरी लेकिन कम', 'desc': '6-7 घंटे की गहरी नींद, फिर ताजा महसूस करना', 'type': 'Pitta'},
            {'text': 'बहुत गहरी', 'desc': 'लंबे समय तक सोना, उठने के बाद सुस्ती', 'type': 'Kapha'}
          ]
        },
        {
          'id': 4,
          'question': 'तनाव (Stress) में आपकी प्रतिक्रिया क्या होती है?',
          'options': [
            {'text': 'चिंता / डर', 'desc': 'जल्दी घबराहट होना, हाथ-पांव कांपना', 'type': 'Vata'},
            {'text': 'गुस्सा / चिड़चिड़ापन', 'desc': 'छोटी बातों पर गुस्सा आना', 'type': 'Pitta'},
            {'text': 'शांत / सुस्त', 'desc': 'भावुक हो जाना, अकेलापन महसूस करना', 'type': 'Kapha'}
          ]
        },
        {
          'id': 5,
          'question': 'आपकी त्वचा (Skin Type) कैसी है?',
          'options': [
            {'text': 'रूखी और ठंडी', 'desc': 'सर्दियों में फटने वाली, खुरदरी', 'type': 'Vata'},
            {'text': 'तैलीय और संवेदनशील', 'desc': 'जल्दी मुंहासे या लालिमा आना', 'type': 'Pitta'},
            {'text': 'मुलायम और ठंडी', 'desc': 'ज्यादा नमी वाली, चमकदार', 'type': 'Kapha'}
          ]
        },
        {
          'id': 6,
          'question': 'आपकी ऊर्जा का स्तर (Energy Level) कैसा है?',
          'options': [
            {'text': 'जल्दी थकान', 'desc': 'काम शुरू करते ही थक जाना', 'type': 'Vata'},
            {'text': 'मध्यम और केंद्रित', 'desc': 'काम में पूरी शक्ति लगाना', 'type': 'Pitta'},
            {'text': 'स्थिर और लंबी', 'desc': 'धीरे लेकिन लंबे समय तक काम करना', 'type': 'Kapha'}
          ]
        },
        {
          'id': 7,
          'question': 'आपको कैसा मौसम (Weather) पसंद है?',
          'options': [
            {'text': 'गर्म मौसम', 'desc': 'ठंड बर्दाश्त नहीं होती', 'type': 'Vata'},
            {'text': 'ठंडा मौसम', 'desc': 'गर्मी और धूप बर्दाश्त नहीं होती', 'type': 'Pitta'},
            {'text': 'सूखा / मध्यम मौसम', 'desc': 'बरसात और नमी में परेशानी होती है', 'type': 'Kapha'}
          ]
        },
        {
          'id': 8,
          'question': 'आपकी याददाश्त (Memory) कैसी है?',
          'options': [
            {'text': 'जल्दी सीखना, जल्दी भूलना', 'desc': 'चीजें याद तो होती हैं पर टिकती नहीं', 'type': 'Vata'},
            {'text': 'मध्यम और तेज', 'desc': 'तथ्यों को अच्छी तरह याद रखना', 'type': 'Pitta'},
            {'text': 'धीरे सीखना, लंबे समय तक याद', 'desc': 'एक बार याद हो जाए तो कभी नहीं भूलते', 'type': 'Kapha'}
          ]
        },
        {
          'id': 9,
          'question': 'आपकी भूख (Appetite) कैसी है?',
          'options': [
            {'text': 'अनिश्चित', 'desc': 'कभी बहुत भूख, कभी बिल्कुल नहीं', 'type': 'Vata'},
            {'text': 'प्रबल', 'desc': 'खाना न मिलने पर गुस्सा आना', 'type': 'Pitta'},
            {'text': 'कम लेकिन स्थिर', 'desc': 'खाना छोड़ने पर भी ज्यादा फर्क नहीं पड़ता', 'type': 'Kapha'}
          ]
        },
        {
          'id': 10,
          'question': 'आपकी सामान्य स्वास्थ्य समस्या क्या है?',
          'options': [
            {'text': 'कब्ज / दर्द', 'desc': 'जोड़ों में दर्द, पेट फूलना', 'type': 'Vata'},
            {'text': 'एसिडिटी / गर्मी', 'desc': 'सीने में जलन, शरीर में गर्मी', 'type': 'Pitta'},
            {'text': 'जुकाम / सुस्ती', 'desc': 'बलगम, शरीर में भारीपन', 'type': 'Kapha'}
          ]
        }
      ];
    } else {
      return [
        {
          'id': 1,
          'question': 'What is your Body Type?',
          'options': [
            {'text': 'Thin / Lean', 'desc': 'Prominent bones, low weight, dry body', 'type': 'Vata'},
            {'text': 'Medium', 'desc': 'Balanced body, neither too thin nor too heavy', 'type': 'Pitta'},
            {'text': 'Large / Heavy', 'desc': 'Heavy body, prone to weight gain, sweats easily', 'type': 'Kapha'}
          ]
        },
        {
          'id': 2,
          'question': 'How is your Digestion?',
          'options': [
            {'text': 'Irregular', 'desc': 'Fluctuating appetite, prone to gas', 'type': 'Vata'},
            {'text': 'Strong', 'desc': 'Strong appetite, prone to acidity', 'type': 'Pitta'},
            {'text': 'Slow', 'desc': 'Low appetite, feeling of heaviness after eating', 'type': 'Kapha'}
          ]
        },
        {
          'id': 3,
          'question': 'How is your Sleep Quality?',
          'options': [
            {'text': 'Light / Interrupted', 'desc': 'Difficulty falling asleep, easily awakened', 'type': 'Vata'},
            {'text': 'Deep but Short', 'desc': '6-7 hours of sound sleep, waking up refreshed', 'type': 'Pitta'},
            {'text': 'Very Deep', 'desc': 'Sleeping for long hours, feeling drowsy after waking', 'type': 'Kapha'}
          ]
        },
        {
          'id': 4,
          'question': 'How do you respond to Stress?',
          'options': [
            {'text': 'Anxiety / Fear', 'desc': 'Quick to worry, feeling nervous', 'type': 'Vata'},
            {'text': 'Anger / Irritability', 'desc': 'Easily frustrated or angry', 'type': 'Pitta'},
            {'text': 'Calm / Withdrawn', 'desc': 'Emotional, seeking solitude', 'type': 'Kapha'}
          ]
        },
        {
          'id': 5,
          'question': 'What is your Skin Type?',
          'options': [
            {'text': 'Dry and Cool', 'desc': 'Rough, prone to cracking in winter', 'type': 'Vata'},
            {'text': 'Oily and Sensitive', 'desc': 'Prone to acne, rashes or redness', 'type': 'Pitta'},
            {'text': 'Soft and Cool', 'desc': 'Moist, smooth, glowing', 'type': 'Kapha'}
          ]
        },
        {
          'id': 6,
          'question': 'How is your Energy Level?',
          'options': [
            {'text': 'Fatigues Easily', 'desc': 'Quick bursts of energy followed by exhaustion', 'type': 'Vata'},
            {'text': 'Moderate and Focused', 'desc': 'Intense and goal-oriented energy', 'type': 'Pitta'},
            {'text': 'Steady and Long', 'desc': 'Endurance-based, consistent energy', 'type': 'Kapha'}
          ]
        },
        {
          'id': 7,
          'question': 'What kind of Weather do you prefer?',
          'options': [
            {'text': 'Warm Weather', 'desc': 'Cannot tolerate cold well', 'type': 'Vata'},
            {'text': 'Cool Weather', 'desc': 'Cannot tolerate heat or direct sun', 'type': 'Pitta'},
            {'text': 'Dry / Moderate', 'desc': 'Bothered by humidity or dampness', 'type': 'Kapha'}
          ]
        },
        {
          'id': 8,
          'question': 'How is your Memory?',
          'options': [
            {'text': 'Quick to learn, quick to forget', 'desc': ' Grasps concepts fast but they don\'t stick', 'type': 'Vata'},
            {'text': 'Moderate and Precise', 'desc': 'Remembers facts and details well', 'type': 'Pitta'},
            {'text': 'Slow to learn, long-lasting', 'desc': 'Takes time to learn but never forgets', 'type': 'Kapha'}
          ]
        },
        {
          'id': 9,
          'question': 'How is your Appetite?',
          'options': [
            {'text': 'Variable', 'desc': 'Sometimes very hungry, sometimes not at all', 'type': 'Vata'},
            {'text': 'Intense', 'desc': 'Gets "hangry" if food is delayed', 'type': 'Pitta'},
            {'text': 'Low but Constant', 'desc': 'Can skip meals without much trouble', 'type': 'Kapha'}
          ]
        },
        {
          'id': 10,
          'question': 'What is a common Health Issue for you?',
          'options': [
            {'text': 'Constipation / Pain', 'desc': 'Joint pain, bloating, or dry stools', 'type': 'Vata'},
            {'text': 'Acidity / Heat', 'desc': 'Heartburn, inflammation, or body heat', 'type': 'Pitta'},
            {'text': 'Cold / Congestion', 'desc': 'Mucus, lethargy, or water retention', 'type': 'Kapha'}
          ]
        }
      ];
    }
  }
}
