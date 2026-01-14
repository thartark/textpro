// TextCraft Pro Email Templates Library
class EmailTemplates {
  constructor() {
    this.templates = [
      {
        id: 'cold-outreach',
        name: 'Cold Outreach Email',
        description: 'Professional cold outreach for business development',
        content: `Subject: {{subject}}

Hi {{firstName}},

I hope this message finds you well. I came across {{company}} and was impressed by your work in {{industry}}.

{{personalizedMessage}}

I'd love to learn more about your current initiatives and explore potential synergies.

Would you be open to a brief call next week?

Best regards,
{{yourName}}
{{yourTitle}}
{{yourCompany}}
{{yourPhone}}`,
        variables: ['firstName', 'company', 'industry', 'personalizedMessage', 'yourName', 'yourTitle', 'yourCompany', 'yourPhone', 'subject']
      },
      {
        id: 'meeting-request',
        name: 'Meeting Request',
        description: 'Professional meeting request email',
        content: `Subject: Meeting Request: {{topic}}

Dear {{name}},

I hope you're having a productive week.

I'm writing to request a meeting to discuss {{topic}}. {{specificReason}}

I'm available on the following dates and times:
- {{dateOption1}}
- {{dateOption2}}
- {{dateOption3}}

Please let me know what works best for your schedule.

Looking forward to connecting.

Best regards,
{{yourName}}
{{yourTitle}}`,
        variables: ['name', 'topic', 'specificReason', 'dateOption1', 'dateOption2', 'dateOption3', 'yourName', 'yourTitle']
      },
      {
        id: 'project-proposal',
        name: 'Project Proposal',
        description: 'Formal project proposal email',
        content: `Subject: Project Proposal: {{projectName}}

Dear {{clientName}},

Thank you for the opportunity to propose our services for {{projectName}}.

As discussed, we recommend the following approach:

{{proposalDetails}}

Key Deliverables:
{{deliverables}}

Timeline: {{timeline}}
Investment: {{investment}}

Next Steps:
{{nextSteps}}

Please let me know if you have any questions or would like to schedule a follow-up call.

Sincerely,
{{yourName}}
{{yourCompany}}`,
        variables: ['clientName', 'projectName', 'proposalDetails', 'deliverables', 'timeline', 'investment', 'nextSteps', 'yourName', 'yourCompany']
      },
      {
        id: 'resignation',
        name: 'Resignation Letter',
        description: 'Professional resignation letter template',
        content: `Dear {{managerName}},

Please accept this letter as formal notification of my resignation from my position as {{yourPosition}} at {{companyName}}. My last day of employment will be {{lastDay}}.

I want to express my sincere gratitude for the opportunities you have provided me during my time at {{companyName}}. I have greatly enjoyed working with you and the team, and I appreciate the support and guidance I've received.

I am committed to ensuring a smooth transition during my remaining time here. Please let me know how I can assist with transferring my responsibilities.

Thank you again for the valuable experience.

Sincerely,
{{yourName}}`,
        variables: ['managerName', 'yourPosition', 'companyName', 'lastDay', 'yourName']
      }
    ];
  }

  getAllTemplates() {
    return this.templates;
  }

  getTemplate(id) {
    return this.templates.find(t => t.id === id);
  }

  processTemplate(templateId, variables = {}) {
    const template = this.getTemplate(templateId);
    if (!template) return '';

    let content = template.content;
    
    // Replace all variables
    for (const [key, value] of Object.entries(variables)) {
      const placeholder = `{{${key}}}`;
      content = content.replace(new RegExp(placeholder, 'g'), value || '');
    }

    // Replace any remaining placeholders with empty strings
    content = content.replace(/\{\{[^}]+\}\}/g, '');

    return content;
  }

  suggestVariables(text) {
    const variables = [];
    const regex = /\{\{([^}]+)\}\}/g;
    let match;
    
    while ((match = regex.exec(text)) !== null) {
      variables.push(match[1]);
    }
    
    return [...new Set(variables)];
  }
}

// Initialize globally
window.textcraftEmailTemplates = new EmailTemplates();
