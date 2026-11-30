library(shiny)
library(dplyr)
library(ggplot2)
library(plotly)

#----- Data Preparation

##-- Data Preparation for task 1 and task 2
#remove all NA p values
#assign NA values in group and parameter_stable_id into Unclassified and Not recorded
#do log transformation for p values, set cap for p_value = 0 into to avoid infinity  
dat <- read.csv("Cleaned_analysis.csv", na.strings = c("", "NA")) %>%
  filter(!is.na(p_value)) %>%
  mutate(group = coalesce(group, "Unclassified"),
         parameter_stable_id = coalesce(parameter_stable_id, "Not recorded"),
         log_p = -log10(pmax(p_value, 1e-85)))

#significant threshold
threshold <- 0.0001   

#short names so the labels fit under the plot
short_names <- c(
  "Blood, clinical chemistry and metabolism"   = "Blood",
  "Brain, behaviour and neurological function" = "Brain",
  "Cardiovascular and respiratory function"    = "Heart",
  "Histopathology and Tissue Analysis"         = "Histology",
  "Imaging and morphology"                     = "Imaging",
  "Immune system and immunophenotyping"        = "Immune",
  "Reproductive and developmental biology"     = "Reproduction",
  "Weight and body composition"                = "Weight",
  "Unclassified"                               = "Unclassified"
)

#assigning variables for task 1 and task 2
groups <- names(short_names)
n_groups <- length(groups)

genes <- sort(unique(dat$gene_symbol))   
phenotypes <- sort(unique(dat$parameter_name))   

##-- Data Preparation for task 3
#exclude unclassified group (genes wit no param_id or parameter)
named <- filter(dat, group != "Unclassified")  

#create a list of gene and their group
cells <- list(named$gene_symbol, named$group)  

#Group p values based on their gene names and group names (variable cells), and sum them 
n_tests <- tapply(named$p_value, cells, length)           
n_sig <- tapply(named$p_value < threshold, cells, sum)      

#Filter only genes with at least 1 significant result
step2 <- rowSums(n_sig, na.rm = TRUE) >= 1.        

n_tests <- n_tests[step2, ]
n_sig <- n_sig[step2, ]

#Count proportion of significant results for genes with at least 1 significant result
prop <- n_sig / n_tests                              
colnames(prop) <- short_names[colnames(prop)]

#Cluster the genes (untested cells count as 0 for this step only)
filled <- prop
filled[is.na(filled)] <- 0
tree <- hclust(dist(filled), method = "ward.D2")

#Put the genes in cluster order, and assign intensity colour for prop
prop <- prop[tree$order, ]
n_tests <- n_tests[tree$order, ]
n_sig <- n_sig[tree$order, ]

#Hover text for every cell
hover <- matrix(paste0("Gene: ", rownames(prop)[row(prop)],
                       "<br>Group: ", colnames(prop)[col(prop)], "<br>",
                       ifelse(is.na(prop), "Not tested",
                              paste0(n_sig, " of ", n_tests, " significant (",
                                     round(100 * prop), "%)"))),
                nrow = nrow(prop))

#Add the significant parameter names to the hover text
#extract parameter name of only significant values
names_only <- ifelse(dat$p_value < threshold, dat$parameter_name, NA)

#create a matrix of genes x groups containing information of tested parameters
#for each parameter name, sort based on gene and group, then 
#remove duplicates, delete NA values, and make them into a single string separaated by line break
sig_names <- tapply(names_only,
                    list(dat$gene_symbol, short_names[dat$group]),
                    function(x) paste(unique(na.omit(x)), collapse = "<br>"))

#reorder the matrix to be the same as heat maps (weve assign reordered prop by tree$order)
sig_names <- sig_names[rownames(prop), colnames(prop)]   
#assign missing description as ""
sig_names[is.na(sig_names)] <- ""                        

#add this new matrix to hover
hover[] <- paste0(hover, "<br>", sig_names)

#Create explanation table below heading
selection <- data.frame(
  "Selection" = c("All genes with a p-value",
                  "At least 1 significant result in the 8 groups"),
  "No of genes" = c(length(genes), sum(step2))
)

#------ Page Layout
ui <- fluidPage(
titlePanel("IMPC Mouse Phenotype Dashboard"),
  
h3("1. Phenotype scores for a knockout mouse"),
  selectizeInput("gene", "Select gene",
                 choices = genes, selected = "Map2k2",
                 options = list(maxOptions = length(genes))),   #show all options
  tags$ul(
    tags$li("Unclassified = genes with a parameter description but no associated parameter_id. 
            Interpret their phenotype context with caution, 
            as they cannot be reliably assigned to a specific phenotype group"),
    tags$li("Per IMPC guideline, a p-value displayed as 0 should be interpreted 
            as numerically or display-limited, rather than as an exact mathematical zero")
    ),  

  plotlyOutput("plot1", height = "500px"),
  
  h4("Results ranked from most to least significant"),
  div(style = "height: 400px; overflow: auto;",   #overflow makes the table scroll
      tableOutput("table1")),
  hr(),
  
h3("2. All knockout mice for a selected phenotype"),
  tags$ul(
    tags$li("Select 'All groups' to display all matching parameter name regardless of group"),
    tags$li("Unclassified = genes with a parameter description but no associated parameter_id. 
            Interpret their phenotype context with caution, 
            as they cannot be reliably assigned to a specific phenotype group"),
    tags$li("Per IMPC guideline, a p-value displayed as 0 should be interpreted 
            as numerically or display-limited, rather than as an exact mathematical zero")
    ),

  #create selection for all groups
  selectInput("group2", "Select a group",
            choices = c("All groups", sort(unique(dat$group)))),
  
  #create selection for phenotype
  selectizeInput("phenotype", "Select or type a phenotype",
                 choices = phenotypes, selected = "Heart weight",
                 options = list(maxOptions = length(phenotypes))),   #show all options
  
  plotlyOutput("plot2", height = "500px"),
  
  h4("Results ranked from most to least significant"),
  div(style = "height: 400px; overflow: auto;",   #overflow makes the table scroll
      tableOutput("table2")),
  hr(),
  
h3("3. Gene clusters by phenotype group profile"),
tags$ul(
  tags$li("Genes were clustered by the proportion of significant results per phenotype group."),
  tags$li("Genes were included if they had at least one parameter with a statistically significant result (p < 0.0001) within that group."),
  tags$li("Unclassified genes were excluded because they have no reliable biological context."),
  tags$li("Colour intensity represents the proportion of significant parameters within each group.",
          tags$ul(
            tags$li("White = no significant parameters in the group, but at least one parameter was tested."),
            tags$li("Grey = no parameters were tested in the group."))),
  
  tags$li("Note that there may be a bias whereby groups with fewer total tests show more intense colours due to higher proportions of significant results."),
  tags$li("Hover over cells for a detailed description of the proportions.")
  ),
  
  tableOutput("selection"),
  
  plotlyOutput("heatmap", height = "6000px")
    )

#----- Server
server <- function(input, output, session) {
  
##Task 1  
  selected_data <- reactive({                #allow immediate respond when switching genes
    req(input$gene)                          #checks whether required input is selectec
    filter(dat, gene_symbol == input$gene)  #filter data of only the selected genes
  })
  
  output$plot1 <- renderPlotly({
    #extract data from selected gene into variable called gene_data
    #group the data by phenotype group
    #arrange parameter within each group alphabetically
    #create variable called position for each parameter using the formula : 
    # match(group,groups) - 0.5 + row_number / n+1. 
      # ex: Blood is the first group, RBC is 2nd parameter in blood group
      # there are 3 parameter in the blood group.  
      # 1 - 0.5 + 2/4 = 1.00
    # this allows 0.25 intervals between parameters
    #create variable called significant to store whether p value < 0.0001
    #create variable called info to store information to display during hover
    gene_data <- selected_data() %>%
      group_by(group) %>%
      arrange(parameter_name, .by_group = TRUE) %>%
      mutate(position = match(group, groups) - 0.5 + row_number() / (n() + 1)) %>%
      ungroup() %>%
      mutate(significant = p_value < threshold,
             info = paste0("Parameter: ", parameter_name,
                           "<br>Stable ID: ", parameter_stable_id,
                           "<br>p-value: ", signif(p_value, 3)))
  
    line_y <- -log10(threshold)          # assign line for p = 0.0001
    top <- max(gene_data$log_p, line_y) * 1.1 + 0.5  # calculate upper limit of graph, changes for each gene
    shaded <- seq(1, n_groups, by = 2)   # create sequence 1, 3, 5 for shading purpose
    
    #Generate plot
    g <- ggplot(gene_data, aes(x = position, y = log_p)) +
      #create shaded rectangles from position of xmin to xmax and ymin to ymax
      annotate("rect", xmin = shaded - 0.5, xmax = shaded + 0.5,
               ymin = 0, ymax = top, fill = "grey92") +
      
      #create dashed line for significance threshold, and add label
      geom_hline(yintercept = line_y, linetype = "dashed") +
      annotate("text", x = 1, y = line_y + top * 0.03,
               label = "p = 0.0001") +
      
      #generate dots, assign color based on significancem and add info to each dot for hover
      geom_point(aes(colour = significant, text = info), size = 1.5) +
      scale_colour_manual(values = c("TRUE" = "firebrick", "FALSE" = "grey60")) +
      
      #edit labels in x and y axis
      #create tick marks, put label of group name, add spacing around each
      scale_x_continuous(breaks = 1:n_groups, labels = unname(short_names),
                         limits = c(0.5, n_groups + 0.5), expand = c(0, 0)) +
      labs(x = "Parameters, in blocks by group", y = "-log10(p-value)") +
      theme_bw() +
      #remove legend explaining dots and background grid lines
      theme(legend.position = "none", panel.grid = element_blank())
    
    #converts ggplot to interactive Ploty, and allow display of text on hover
    ggplotly(g, tooltip = "text")
  })
  
  #Display a table that list p value from smallest
  output$table1 <- renderTable({
    selected_data() %>%
      arrange(p_value) %>%                      # smallest p-value first
      transmute("Rank" = row_number(),
                "Gene accession ID" = gene_accession_id,
                "Analysis ID" = analysis_id,
                "Significant" = ifelse(p_value < threshold, "Yes", "No"),
                "p-value" = sprintf("%.3g", p_value),
                "Parameter" = parameter_name,
                "Stable ID" = parameter_stable_id,
                "Group" = group,
                "Procedure" = suffix_desc,
                "Allele" = allele_symbol,
                "Strain" = strain_name,
                "Life stage" = mouse_life_stage,
                across(starts_with("lacz_")))
    #striped alternates row background colors
    #hover highlights a row when mouse pointer moves over it 
    #na = "Not recorde" displayes "Not recorded" whenever a value is missing
  }, striped = TRUE, hover = TRUE, na = "Not recorded")

##Task 2
  #Provide logic for which parameter name apear in dropdown
  observeEvent(input$group2, {
    if (input$group2 == "All groups") {
      choices <- phenotypes
    } else {
      choices <- sort(unique(dat$parameter_name[dat$group == input$group2]))
    }
    updateSelectizeInput(session, "phenotype", choices = choices,
                         selected = if ("Heart weight" %in% choices) "Heart weight" else choices[1])
  })
  
  #Provide logic for which data appear in plot and table
  phenotype_data <- reactive({
    req(input$phenotype)
    d <- filter(dat, parameter_name == input$phenotype)
    
    #If drop down chose specific group, only display data of that particular group 
    #by default, if All groups is chosen, dsiplay all data with that given parameter name 
    if (input$group2 != "All groups") {
      d <- filter(d, group == input$group2)
    }
    
    req(nrow(d) > 0)   #continues only if at least one row remains
    d                  #returns the final rows
  })
  
  #Display plot
  output$plot2 <- renderPlotly({
    gene_points <- phenotype_data() %>%
      mutate(position = match(gene_symbol, sort(unique(gene_symbol))),  
             significant = p_value < threshold,
             info = paste0("Gene: ", gene_symbol,
                           "<br>Stable ID: ", parameter_stable_id,
                           "<br>p-value: ", signif(p_value, 3)))
    
    line_y <- -log10(threshold)
    top <- max(gene_points$log_p, line_y) * 1.1 + 0.5
    
    g <- ggplot(gene_points, aes(x = position, y = log_p)) +
      geom_point(aes(colour = significant, text = info), size = 2) +
      geom_hline(yintercept = line_y, linetype = "dashed") +
      annotate("text", x = 1, y = line_y + top * 0.03,
               label = "p = 0.0001", hjust = 0) +
      scale_colour_manual(values = c("TRUE" = "firebrick", "FALSE" = "grey60")) +
      coord_cartesian(ylim = c(0, top)) +
      labs(x = "Knockout genes (A to Z)", y = "-log10(p-value)") +
      theme_bw() +
      theme(legend.position = "none", panel.grid = element_blank(),
            axis.text.x = element_blank(), axis.ticks.x = element_blank())
    
    ggplotly(g, tooltip = "text")
  })
  
  output$table2 <- renderTable({
    phenotype_data() %>%
      arrange(p_value) %>%                      # smallest p-value first
      transmute(Rank = row_number(),
                "Gene accession ID" = gene_accession_id,
                "Analysis ID" = analysis_id,
                Significant = ifelse(p_value < threshold, "Yes", "No"),
                "p-value" = sprintf("%.3g", p_value),
                Gene = gene_symbol,
                Group = group,
                "Stable ID" = parameter_stable_id,
                Allele = allele_symbol,
                Strain = strain_name,
                "Life stage" = mouse_life_stage,
                across(starts_with("lacz_")))
  }, striped = TRUE, hover = TRUE, na = "Not recorded")
  
##Task 3
  #Display selecton table below heading and explanation
  output$selection <- renderTable(selection, striped = TRUE)
  
  #Display heatmap 
  output$heatmap <- renderPlotly({
    plot_ly(x = colnames(prop), y = rownames(prop), z = prop,
            type = "heatmap", text = hover, hoverinfo = "text",
            colors = c("white", "orange", "firebrick"), zmin = 0, zmax = 1,
            xgap = 0.5, ygap = 0.5, #allow 0.5 space for each cell
            colorbar = list(title = "Proportion<br>significant")) %>%
      layout(yaxis = list(title = "Genes", autorange = "reversed",
                          categoryorder = "array",
                          categoryarray = rownames(prop),
                          dtick = 1,                 # label every gene
                          showgrid = FALSE),
             xaxis = list(showgrid = FALSE),
             plot_bgcolor = "grey")
  })
}

shinyApp(ui, server)